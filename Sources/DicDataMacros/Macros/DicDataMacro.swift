import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

private extension DeclGroupSyntax {
    /// 매크로 적용가능 체크
    func isValidMacro() throws {
        if let _ = self.as(ClassDeclSyntax.self) {
        }
        else if let _ = self.as(StructDeclSyntax.self) {
        }
        else {
            throw CustomError.message("이 매크로는 class, struct에만 적용할 수 있습니다.")
        }
    }
}


public struct DicDataMacro : MemberMacro {
    public static func expansion(of node: AttributeSyntax, providingMembersOf declaration: some DeclGroupSyntax, in context: some MacroExpansionContext) throws -> [DeclSyntax] {
        try declaration.isValidMacro()
        
        let modifier_public = declaration.modifiers.isPublic ? "public " : ""
        var rtn_val:[DeclSyntax] = []
        
        let isClass = declaration.is(ClassDeclSyntax.self)
        let isStruct = declaration.is(StructDeclSyntax.self)
        var isFinal:Bool = false
        var isInheritance:Bool = false
//        var isInheritanceEtc:Bool = false
        var isInheritanceNSObject:Bool = false
        
        if isClass {
            let inheritanceTypes:InheritedTypeListSyntax = declaration.getInheritedTypes()
            isInheritance = !inheritanceTypes.isEmpty
            if isInheritance {
                isInheritanceNSObject = inheritanceTypes.contains("NSObject")
            }
            isFinal = declaration.modifiers.contains(where: { $0.name.text == "final" })
        }
        else if isStruct {
            isFinal = true
        }
        
        let modifier_private = isFinal ? "private " : ""
        rtn_val.append("\(raw:modifier_private)var _dicData: [String: Any?] = [:]")
        
        rtn_val.append(
        """
            \(raw:modifier_public)var rawDictionary: [String: Any?] { _dicData }
        """)
        
        var hasInitializer = false
        for member in declaration.memberBlock.members {
            if member.decl.is(InitializerDeclSyntax.self) {
                hasInitializer = true
                break
            }
        }
//        dictionary
        // [Default init value set]
        let arr_property = declaration.getProperties()
        var arr_kv = [(name:String, value:String)]()
        var arr_ktv = [(name:String, type:String, value:String)]()
        
        arr_property.forEach({ member in
//            if let nameType = member.getNameAndType, let init_value = member.bindings.first?.initializer?.value.description {
//                arr_ktv.append((name:nameType.name, type:nameType.type, value:init_value))
//                arr_kv.append((name:nameType.name, value:init_value))
//            }
            // 그냥 self값 가져오게 value는 변수 이름으로 지정
            if let nameType = member.getNameAndType {
                arr_ktv.append((name:nameType.name, type:nameType.type, value:nameType.name))
                arr_kv.append((name:nameType.name, value:nameType.name))
            }
        })
//        print(arr_kv.first?.name, arr_kv.first?.value)
        
        func make_getKV() -> String {
            
            let s = arr_kv.map { (name: String, value: String) in
                "(key:\"\(name)\", value:\(name))"
            }.joined(separator: ",")
            
            let s2 = arr_ktv.map({
                "(key:\"\($0.name)\", type:\"\($0.type)\", value:\($0.name))"
            }).joined(separator: ",")
            
            return """
            func getKV() -> [(key:String, value:Any?)] {
                [\(s)]
            }
            
            func getKTV() -> [(key:String, type:String, value:Any?)] {
                [\(s2)]
            }
            
            func getValidKV() -> [(key:String, value:Any)] {
                DicData.optionalBinding(getKV())
            }
            
            func getKVDic() -> [String:Any?]{
                var dic:[String:Any?] = [:]
                let kv = getKV()
                kv.forEach({
                    dic[$0.key] = $0.value
                })
                return dic
            }
            
            @discardableResult
            func print() -> String {
                "[" + getKV().map({
                    return "\\($0.key):\\(DicData.StringRepresentation($0.value))"
                }).joined(separator: ", ") + "]"
            }
            """
        }
        
        let hasMembers = arr_kv.count > 0
        if isClass {
            let super_init = isInheritanceNSObject ? "super.init()" : ""
            if hasMembers {
                rtn_val.append("""
                required \(raw: modifier_public)init(_ dicData: [String: Any?]? = nil) {
                    \(raw:super_init)
                    mergeBase(dicData)
                }
                """)
            }
            else {
                rtn_val.append("""
                required \(raw: modifier_public)init(_ dicData: [String: Any?]? = nil) {
                    \(raw:super_init)
                    if let dicData {
                        DicData.merge(&_dicData, dicData)
                    }
                }
                """)
            }
            
            rtn_val.append("""
            \(raw:make_getKV())
            """)
            
            func make_bound() -> DeclSyntax {
                """
                \(raw: modifier_public)func bound(_ dicData: [String: Any?]? = nil){
                    if let dicData {
                        DicData.mergeKeyCheck(&_dicData, dicData)
                    }
                }
                
                \(raw: modifier_public)func bound(_ data: DictionaryRepresentable){
                    bound(data.rawDictionary)
                }
                """
            }
            rtn_val.append(make_bound())
            
            rtn_val.append("""
                private func mergeBase(_ dicData: [String: Any?]? = nil) {
                    var tmp = self.getKVDic()
                    if let dicData {    
                        DicData.mergeKeyCheck(&tmp, dicData)
                    }
                    DicData.merge(&_dicData, tmp)
                }
                """)
        }
        else if isStruct {
            // sturct는 상속이 없으므로 isInheritance는 당연히 false
            if hasInitializer {
                
            }
            else {
                rtn_val.append("""
                \(raw:modifier_public)init(_ dic: [String: Any?]? = nil) {
                    mergeBase(dic)
                }
                """)
            }
            
            rtn_val.append("""
            \(raw:make_getKV())
            """)
            
            func make_bound() -> DeclSyntax {
                """
                \(raw: modifier_public)mutating func bound(_ dicData: [String: Any?]? = nil){
                    if let dicData {
                        DicData.mergeKeyCheck(&_dicData, dicData)
                    }
                }
                
                \(raw: modifier_public)mutating func bound(_ data: DictionaryRepresentable){
                    bound(data.rawDictionary)
                }
                """
            }
            rtn_val.append(make_bound())
            
            
            rtn_val.append("""
                private mutating func mergeBase(_ dicData: [String: Any?]? = nil) {
                    var tmp = self.getKVDic()
                    if let dicData {    
                        DicData.mergeKeyCheck(&tmp, dicData)
                    }
                    DicData.merge(&_dicData, tmp)
                }
                """)
        }
        
        return rtn_val
    }
}

extension DicDataMacro : MemberAttributeMacro {
    public static func expansion(of node: AttributeSyntax, attachedTo declaration: some DeclGroupSyntax, providingAttributesFor member: some DeclSyntaxProtocol, in context: some MacroExpansionContext) throws -> [AttributeSyntax] {
        try declaration.isValidMacro()
        
        guard let _ = member.asPropertyMember() else {
            return []
        }

        return [
            AttributeSyntax(
                leadingTrivia: [.newlines(1), .spaces(2)],
                attributeName: IdentifierTypeSyntax(
                    name: .identifier("DicDataProperty")
                )
            )
        ]
    }
}

extension DicDataMacro : ExtensionMacro {
    public static func expansion(of node: SwiftSyntax.AttributeSyntax, attachedTo declaration: some SwiftSyntax.DeclGroupSyntax, providingExtensionsOf type: some SwiftSyntax.TypeSyntaxProtocol, conformingTo protocols: [SwiftSyntax.TypeSyntax], in context: some SwiftSyntaxMacros.MacroExpansionContext) throws -> [SwiftSyntax.ExtensionDeclSyntax] {
        try declaration.isValidMacro()
        
        var rtn_val:[DeclSyntax] = []
        rtn_val.append("""
        extension \(type.trimmed) : DictionaryRepresentable { }
        """)
        return rtn_val.compactMap({ $0.as(ExtensionDeclSyntax.self) })
    }
}

//
//  DicDataSubMacro.swift
//  DicData
//
//  Created by SangWoo So on 8/8/25.
//

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

private extension DeclGroupSyntax {
    /// 매크로 적용가능 체크
    func isValidMacro() throws {
        if let _ = self.as(ClassDeclSyntax.self) {
        }
        else {
            throw CustomError.message("이 매크로는 class에만 적용할 수 있습니다.")
        }
    }
}

public struct DicDataSubMacro : MemberMacro {
    public static func expansion(of node: AttributeSyntax, providingMembersOf declaration: some DeclGroupSyntax, in context: some MacroExpansionContext) throws -> [DeclSyntax] {
        try declaration.isValidMacro()
        
        let modifier_public = declaration.modifiers.isPublic ? "public " : ""
        var rtn_val:[DeclSyntax] = []
        
        let isClass = declaration.is(ClassDeclSyntax.self)
        
        
        let hasInitializer = declaration.hasInitFunction
        
        // [Default init value set]
        let arr_property = declaration.getProperties()
        var arr_kv = [(name:String, value:String)]()
        var arr_ktv = [(name:String, type:String, value:String)]()
        arr_property.forEach({ member in
            
            // 그냥 self값 가져오게 value는 변수 이름으로 지정
            if let nameType = member.getNameAndType {
                arr_ktv.append((name:nameType.name, type:nameType.type, value:nameType.name))
                arr_kv.append((name:nameType.name, value:nameType.name))
            }
        })
        
        func make_getKV() -> String {
            let s = arr_kv.map { (name: String, value: String) in
                "(key:\"\(name)\", value:\(value))"
            }.joined(separator: ",")
            
            let s2 = arr_ktv.map({
                "(key:\"\($0.name)\", type:\"\($0.type)\", value:\($0.value))"
            }).joined(separator: ",")
            
            return """
            
            override func getKV() -> [(key:String, value:Any?)] {
                super.getKV() + [\(s)]
            }
            
            override func getKTV() -> [(key:String, type:String, value:Any?)] {
                super.getKTV() + [\(s2)]
            }
            
            override func getValidKV() -> [(key:String, value:Any)] {
                DicData.optionalBinding(getKV())
            }
            
            override func getKVDic() -> [String:Any?]{
                var dic:[String:Any?] = [:]
                let kv = getKV()
                kv.forEach({
                    dic[$0.key] = $0.value
                })
                return dic
            }
            
            @discardableResult
            override func print() -> String {
                "[" + self.getKV().map({
                    return "\\($0.key):\\(DicData.StringRepresentation($0.value))"
                }).joined(separator: ", ") + "]"
            }
            """
        }
        
        let hasMembers = arr_kv.count > 0
        
        if isClass {
            /* 조건 정의
             isInheritance 이 있는가? - 상속
             hasInitializer 이 있는가? - 생성자
             상속 했으면 상속한 클래스에서 initialize 존재할 확률 존재함
             상속했으면 final 선언할 필요 없음
            */
            
            if hasMembers {
                rtn_val.append("""
                required \(raw: modifier_public)init(_ dicData: [String: Any?]? = nil) {
                    super.init()
                    self.mergeBase(dicData)
                }
                """)
                
                rtn_val.append("""
                \(raw:make_getKV())
                """)
            }
            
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
        
        return rtn_val
    }
}

extension DicDataSubMacro : MemberAttributeMacro {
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

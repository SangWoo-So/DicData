import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

extension VariableDeclSyntax {
    var isStoredProperty: Bool {
        guard let binding = bindings.first, bindings.count == 1, !isLazyProperty, !isConstant else {
            return false
        }
        switch binding.accessorBlock?.accessors {
        case .accessors(let node):
            for idx in node {
                switch idx.accessorSpecifier {
                case .keyword(.willSet), .keyword(.didSet):
                    break
                default:
                    return false
                }
                return true
            }
            return true
        case .getter:
            return false
        case .none:
            return true
        }
    }

    var isPrivate: Bool {
        for mod in modifiers {
            if mod.name.text == "private" && mod.detail?.detail.text != "set" {
                return true
            }
        }
        return false
    }

    var isLazyProperty: Bool {
        modifiers.contains { $0.name.tokenKind == .keyword(Keyword.lazy) }
    }

    var isConstant: Bool {
        bindingSpecifier.tokenKind == .keyword(Keyword.let) && bindings.first?.initializer != nil
    }

    var name: String? {
        guard let patternBinding:PatternBindingSyntax = bindings.first else { return nil }
        guard let name = patternBinding.pattern.as(IdentifierPatternSyntax.self)?.identifier else {
            return nil
        }
        return name.text
    }

    var getNameAndType: (name: String, type: String)? {
        guard let patternBinding = bindings.first else { return nil }
        guard let name = patternBinding.pattern.as(IdentifierPatternSyntax.self)?.identifier,
//              let type = patternBinding.typeAnnotation?.type.as(IdentifierTypeSyntax.self)?.name else {
              let type = patternBinding.typeAnnotation?.type.removeOptional.as(IdentifierTypeSyntax.self)?.name else {
            return nil
        }
        let optional_mark:String = {
            if let type = patternBinding.typeAnnotation?.type {
//                type.description
                if type.is(OptionalTypeSyntax.self) {
                    return "?"
                }
                else if type.is(ImplicitlyUnwrappedOptionalTypeSyntax.self) {
                    return "!"
                }
            }
            return ""
        }()
        return (name: name.text, type: type.text + (optional_mark))
    }
}

extension DeclGroupSyntax {
    /// Get the stored properties from the declaration based on syntax.
    func storedProperties() -> [VariableDeclSyntax] {
        memberBlock.members.compactMap { member in
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                    variable.isStoredProperty
            else {
                return nil
            }
            return variable
        }
    }

    var hasInitFunction: Bool {
        memberBlock
            .members
            .contains { member in
                guard member.decl.as(InitializerDeclSyntax.self) != nil else {
                    return false
                }
                return true
            }
    }
    
    
    func getProperties() -> [VariableDeclSyntax] {
        self.memberBlock.members.compactMap({ $0.decl.asPropertyMember() })
    }
    
    /// 참조타입 있는지 확인
    func hasInheritance() -> Bool {
        // 상속받는게 한개라도 있는 경우 무시(매크로 특성상 상속받는것까지 따라가서 확인 불가함)
        getInheritedTypes().count > 0
    }
    
    /// 참조타입 가져오기
    func getInheritedTypes() -> InheritedTypeListSyntax {
        let inheritanceClause: InheritanceClauseSyntax? = {
            if let classDeclaration = self.as(ClassDeclSyntax.self) {
                return classDeclaration.inheritanceClause
            }
            else if let structDeclaration = self.as(StructDeclSyntax.self) {
                return structDeclaration.inheritanceClause
            }
            return nil
//            else if let structDeclaration = self.as(StructDeclSyntax.self) {
//                structDeclaration.inheritanceClause
//            }
//            else {
//                throw CustomError.message("상속은 class 에만 적용할 수 있습니다.")
//            }
        }()
        return inheritanceClause?.inheritedTypes ?? []
    //    guard let inheritedTypes = inheritanceClause?.inheritedTypes else { return [] }
    //    guard let except, !except.isEmpty else {
    //        return inheritedTypes
    //    }
    //
    //    return inheritedTypes.filter({
    //        guard let typeName = $0.type.identifierName else {
    //            return false
    //        }
    //        return !except.contains(typeName)
    //    })
    }
    /// 특정이름 제외한 참조타입 가져오기
    func getInheritedTypes(except: String...) -> InheritedTypeListSyntax {
        let inheritedTypes = getInheritedTypes()
        guard !except.isEmpty else {
            return inheritedTypes
        }
//
//        let inheritanceClause: InheritanceClauseSyntax? = try {
//            if let classDeclaration = declaration.as(ClassDeclSyntax.self) {
//                classDeclaration.inheritanceClause
//            } else if let structDeclaration = declaration.as(StructDeclSyntax.self) {
//                structDeclaration.inheritanceClause
//            } else {
//                throw CustomError.message("이 매크로는 class, struct에만 적용할 수 있습니다.")
//            }
//        }()
//    //    return inheritanceClause?.inheritedTypes ?? []
//        guard let inheritedTypes = inheritanceClause?.inheritedTypes else { return [] }
//        guard let except, !except.isEmpty else {
//            return inheritedTypes
//        }

        return inheritedTypes.filter({
            guard let typeName = $0.type.identifierName else {
                return false
            }
            return !except.contains(typeName)
        })
    }
}

extension DeclSyntaxProtocol {
    
    func asPropertyMember() -> VariableDeclSyntax?{
        guard let property = self.as(VariableDeclSyntax.self),
              property.isStoredProperty && !property.isPrivate
        else {
            return nil
        }
        
        // Ignore if manually set @DicDataProperty.
        if property.attributes.getAttributedElement("DicDataProperty") != nil || property.attributes.getAttributedElement("DicDataPropertyDic") != nil {
            return nil
        }

        // Ignore private variables.
        if property.modifiers.contains(where: { $0.name.text == "private" || $0.name.text == "static" }) {
            return nil
        }
        guard let type = property.bindings.first?.typeAnnotation?.type else {
            return nil
        }
        
        guard type.isPrimitive else {
            return nil
        }
        
        return property
    }
}

extension AttributeSyntax {
    func getOption() -> String? {
        return arguments?.as(LabeledExprListSyntax.self)?.first?.expression
            .as(MemberAccessExprSyntax.self)?.declName.baseName.text
    }
}

extension AttributeListSyntax {
    func getAttributedElement(_ macroName: String) -> AttributeListSyntax.Element? {
        self.first {
            $0.as(AttributeSyntax.self)?
                .attributeName
                .as(IdentifierTypeSyntax.self)?
                .description == macroName
        }
    }

    // Only support to get first parameter
    func getAttributeElementParameter(_ macroName: String) -> TokenSyntax? {
        if let element = self.getAttributedElement(macroName),
            let expr = element.getExprSyntax(),
            let name = expr.as(StringLiteralExprSyntax.self)?.segments.first,
            let content = name.as(StringSegmentSyntax.self)?.content {
            return content
        }
        return nil

    }
}

extension AttributeListSyntax.Element {
    func getExprSyntax(_ argumentName: String? = nil) -> ExprSyntax? {
        if let argumentName {
            self
                .as(AttributeSyntax.self)?
                .arguments?
                .as(LabeledExprListSyntax.self)?
                .first(where: {
                    $0.label?.text == argumentName
                })?
                .expression
        } else {
            self
                .as(AttributeSyntax.self)?
                .arguments?
                .as(LabeledExprListSyntax.self)?
                .first?
                .expression
        }
    }
}

extension DeclModifierListSyntax {
    var isPublic: Bool {
        if self.contains(where: {
            $0.name.text == "public"
        }) {
            return true
        }
        return false
    }
    
    var isStatic: Bool {
        let contain = self.contains(where: { $0.name.text == "static" })
        return contain
    }
}

private let primitiveTypes = [
    "Bool",
    "Int", "UInt",
    "Int8", "Int16", "Int32", "Int64",
    "UInt8", "UInt16", "UInt32", "UInt64",
    "Float", "Double",
    "String",
    "Date",
]

extension TypeSyntax {
    var isPrimitive:Bool {
        guard let typeName = self.identifierName else {
            return false
        }
        return primitiveTypes.contains(typeName)
    }
    
    var rawType: TypeSyntax {
        if let optional = self.as(OptionalTypeSyntax.self) {
            if let array = optional.wrappedType.as(ArrayTypeSyntax.self) {
                return array.element
            } else {
                return optional.wrappedType
            }
        }
        else if let optional = self.as(ImplicitlyUnwrappedOptionalTypeSyntax.self) {
            if let array = optional.wrappedType.as(ArrayTypeSyntax.self) {
                return array.element
            } else {
                return optional.wrappedType
            }
        }
        else if let array = self.as(ArrayTypeSyntax.self) {
            return array.element
        }
        else {
            return self
        }
    }

    var isOptional: Bool {
        self.is(OptionalTypeSyntax.self)
        || self.is(ImplicitlyUnwrappedOptionalTypeSyntax.self)
    }

    var isArray: Bool {
        if let optional = self.as(OptionalTypeSyntax.self) {
            optional.wrappedType.is(ArrayTypeSyntax.self)
        }
        else if let optional = self.as(ImplicitlyUnwrappedOptionalTypeSyntax.self) {
            optional.wrappedType.is(ArrayTypeSyntax.self)
        }
        else {
            self.is(ArrayTypeSyntax.self)
        }
    }

    var removeOptional: TypeSyntax {
//        self.as(OptionalTypeSyntax.self)?.wrappedType ?? self
        if let wrappedType = self.as(OptionalTypeSyntax.self)?.wrappedType {
            return wrappedType
        }
        else if let wrappedType = self.as(ImplicitlyUnwrappedOptionalTypeSyntax.self)?.wrappedType {
            return wrappedType
        }
        return self
    }

    var identifierName: String? {
        self.rawType.as(IdentifierTypeSyntax.self)?.name.text
    }

}

extension TokenSyntax {
    var identifierName: String {
        self.text.replacingOccurrences(of: "`", with: "")
    }
}


extension InheritedTypeListSyntax {
    func contains(_ type: String) -> Bool {
        self.contains(where: { $0.type.identifierName == type })
    }
    
    func filter(_ type: String...) -> Self {
        self.filter({
            guard let identifierName = $0.type.identifierName else {
                return false
            }
            return type.contains(identifierName)
        })
    }
    
    func except(_ type: String...) -> Self {
        self.filter({
            guard let identifierName = $0.type.identifierName else {
                return false
            }
            return !type.contains(identifierName)
        })
    }
}

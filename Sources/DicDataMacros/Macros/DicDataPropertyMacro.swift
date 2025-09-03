//
//  DicDataPropertyMacro.swift
//  DicData
//
//  Created by SangWoo So on 8/8/25.
//

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct DicDataPropertyMacro : AccessorMacro {
    /// AccessorMacro : Getter / Setter 추가
    public static func expansion<
        Context: MacroExpansionContext,
        Declaration: DeclSyntaxProtocol
    >(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: Declaration,
        in context: Context
    ) throws -> [AccessorDeclSyntax] {
        
        guard let varDecl = declaration.as(VariableDeclSyntax.self),
            let binding = varDecl.bindings.first,
            let identifier = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier,
            binding.accessorBlock == nil,
            let type = binding.typeAnnotation?.type
        else {
            return []
        }

        // Ignore the "_dicData" variable.
        if identifier.text == "_dicData" {
            return []
        }

        // Ignore the "rawDictionary" variable.
        if identifier.text == "rawDictionary" {
            return []
        }

        let defaultValue = binding.initializer?.value
        
        if type.isOptional == false && defaultValue == nil {
            throw CustomError.message("non-optional stored property must have an initializer")
        }

        var dictionaryKey = identifier
        // Update dictionary key if specified
        if let argument = node.arguments?.as(LabeledExprListSyntax.self)?.first?
            .expression.as(StringLiteralExprSyntax.self)?.segments.first?
            .as(StringSegmentSyntax.self)?.content {
            dictionaryKey = argument
        }

        if type.isPrimitive == false {
            return dictionaryRepresentableProperty(key: dictionaryKey, defaultValue: defaultValue, type: type)
        } else {
            return primitiveProperty(key: dictionaryKey, defaultValue: defaultValue, type: type)
        }
    }

    private static func dictionaryRepresentableProperty(
        key: TokenSyntax,
        defaultValue: ExprSyntax?,
        type: TypeSyntax
    ) -> [AccessorDeclSyntax] {
        let returnValue: ExprSyntax = defaultValue ?? "nil"
        let newValue: ExprSyntax = type.isOptional ? "newValue?" : "newValue"

        if type.isArray {
            return [
                """
                get {
                    guard let values = _dicData[\(literal: key.identifierName)] as? [Any] else {
                        return \(returnValue)
                    }
                    return values.compactMap { DicData.decode(\(type.rawType.trimmed).self, value: $0) }
                }
                """,
                setter(key, value: "\(newValue).compactMap { DicData.encode($0) }")
            ]
        } else {
            return [
                """
                get {
                    guard let value = _dicData[\(literal: key.identifierName)] else {
                        return \(returnValue)
                    }
                    return DicData.decode(\(type.rawType.trimmed).self, value: value) ?? \(returnValue)
                }
                """,
                setter(key, value: "DicData.encode(newValue)")
            ]
        }
    }

    private static func setter(_ key: TokenSyntax, value: ExprSyntax) -> AccessorDeclSyntax {
        """
        set {
            \(_dicData(for: key)) = \(value)
        }
        """
    }

    private static func primitiveProperty(key: TokenSyntax, defaultValue: ExprSyntax?, type: TypeSyntax) -> [AccessorDeclSyntax] {
        return [
            primitiveGetter(key: key, defaultValue: defaultValue, type: type),
            setter(key, value: "newValue")
        ]
    }

    private static func primitiveGetter(key: TokenSyntax, defaultValue: ExprSyntax?, type: TypeSyntax) -> AccessorDeclSyntax {

        let castType = type.removeOptional.trimmed
        
        if let defaultValue, defaultValue.description != "nil" {
            return """
                get {
                    \(_dicData(for: key)) as? \(castType) ?? \(defaultValue)
                }
                """
        } else {
            return """
                get {
                    \(_dicData(for: key)) as? \(castType)
                }
                """
        }
    }
    
    private static func _dicData(for key: TokenSyntax, default defaultValue: ExprSyntax? = nil) -> TokenSyntax {
        if let defaultValue {
            "_dicData[\(literal: key.identifierName), default: \(defaultValue)]"
        } else {
            "_dicData[\(literal: key.identifierName)]"
        }
    }
}

public struct DicDataPropertyDicMacro : AccessorMacro {
    /// AccessorMacro : Getter / Setter 추가
    public static func expansion<
        Context: MacroExpansionContext,
        Declaration: DeclSyntaxProtocol
    >(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: Declaration,
        in context: Context
    ) throws -> [AccessorDeclSyntax] {
        
        guard let varDecl = declaration.as(VariableDeclSyntax.self),
            let binding = varDecl.bindings.first,
            let identifier = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier,
            binding.accessorBlock == nil,
            let type = binding.typeAnnotation?.type
        else {
            return []
        }

        // Ignore the "_dicData" variable.
        if identifier.text == "_dicData" {
            return []
        }

        // Ignore the "rawDictionary" variable.
        if identifier.text == "rawDictionary" {
            return []
        }

        let defaultValue = binding.initializer?.value
        
        if type.isOptional == false && defaultValue == nil {
            throw CustomError.message("non-optional stored property must have an initializer")
        }
        
        let propertyName = identifier
        // Update dictionary key if specified
        var argumentKey:TokenSyntax?
        if let argument = node.arguments?.as(LabeledExprListSyntax.self)?.first?
            .expression.as(StringLiteralExprSyntax.self)?.segments.first?
            .as(StringSegmentSyntax.self)?.content {
            argumentKey = argument
        }
        guard let argumentKey else {
            throw CustomError.message("need DictionaryName")
        }

        if type.isPrimitive == false {
            return dictionaryRepresentableProperty(dicName: argumentKey, key: propertyName, defaultValue: defaultValue, type: type)
        } else {
            return primitiveProperty(dicName: argumentKey, key: propertyName, defaultValue: defaultValue, type: type)
        }
    }
    
    private static func dictionaryRepresentableProperty(
        dicName: TokenSyntax,
        key: TokenSyntax,
        defaultValue: ExprSyntax?,
        type: TypeSyntax
    ) -> [AccessorDeclSyntax] {
        let returnValue: ExprSyntax = defaultValue ?? "nil"
        let newValue: ExprSyntax = type.isOptional ? "newValue?" : "newValue"

        if type.isArray {
            return [
                """
                get {
                    guard let values = _dicData[\(literal: key.identifierName)] as? [Any] else {
                        return \(returnValue)
                    }
                    return values.compactMap { DicData.decode(\(type.rawType.trimmed).self, value: $0) }
                }
                """,
                setter(dicName:dicName, key:key, value: "\(newValue).compactMap { DicData.encode($0) }")
            ]
        } else {
            return [
                """
                get {
                    guard let value = _dicData[\(literal: key.identifierName)] else {
                        return \(returnValue)
                    }
                    return DicData.decode(\(type.rawType.trimmed).self, value: value) ?? \(returnValue)
                }
                """,
                setter(dicName:dicName, key:key, value: "DicData.encode(newValue)")
            ]
        }
    }

    private static func setter(dicName: TokenSyntax, key: TokenSyntax, value: ExprSyntax) -> AccessorDeclSyntax {
//        """
//        set {
//            \(_dicData(for: key)) = \(value)
//        }
//        """
        """
        set {
            \(raw:dicName.identifierName)[\(literal: key.identifierName)] = \(value)
        }
        """
    }

    private static func primitiveProperty(dicName: TokenSyntax, key: TokenSyntax, defaultValue: ExprSyntax?, type: TypeSyntax) -> [AccessorDeclSyntax] {
        return [
            primitiveGetter(dicName: dicName, key: key, defaultValue: defaultValue, type: type),
            setter(dicName:dicName, key:key, value: "newValue")
        ]
    }

    private static func primitiveGetter(dicName: TokenSyntax, key: TokenSyntax, defaultValue: ExprSyntax?, type: TypeSyntax) -> AccessorDeclSyntax {

        let castType = type.removeOptional.trimmed

        if let defaultValue, defaultValue.description != "nil" {
//            return """
//                get {
//                    \(_dicData(for: key, default: defaultValue)) as? \(castType) ?? \(defaultValue)
//                }
//                """
            return """
                get {
                    \(raw:dicName.identifierName)[\(literal: key.identifierName)] as? \(castType) ?? \(defaultValue)
                }
                """
        } else {
            return """
                get {
                    \(raw:dicName.identifierName)[\(literal: key.identifierName)] as? \(castType)
                }
                """
        }
    }
    
}

//
//  MacroPlugin.swift
//  DicData
//
//  Created by SangWoo So on 8/6/25.
//

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

@main
struct DicDataPlugin: CompilerPlugin {
    let providingMacros: [Macro.Type] = [
        StringifyMacro.self,
        DicDataMacro.self,
        DicDataSubMacro.self,
        DicDataPropertyMacro.self,
        DicDataPropertyDicMacro.self,
    ]
}

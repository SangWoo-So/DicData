//
//  DicDataRepresenatable.swift
//  DicData
//
//  Created by SangWoo So on 8/6/25.
//

import Foundation

/// A protocol that enables `@`DictionaryStorage` to encode/decode custom data.
///
/// Confirm to this protocol with your custom data so that `@DictionaryStorage` can encode/decode it.
public protocol DictionaryRepresentable {
    var rawDictionary: [String: Any?] { get }
    init(_ dicData: [String: Any?]?)
}

public struct DicData {}

public extension DicData {

    static func decode<T>(_ type: T.Type, value: Any?) -> T? where T: DictionaryRepresentable {
        if let dict = value as? [String: Any?] {
            return type.init(dict)
        }
        return nil
    }

    static func decode<T, U>(_ type: T.Type, value: Any?) -> T? where T: RawRepresentable<U> {
        if let value = value as? U {
            return type.init(rawValue: value)
        }
        return nil
    }

}

public extension DicData {

    static func encode<T>(_ value: T?) -> Any? where T: DictionaryRepresentable {
        return value?.rawDictionary
    }

    static func encode<T, U>(_ value: T?) -> Any? where T: RawRepresentable<U> {
        return value?.rawValue
    }
}

public extension DicData {
    static func merge(_ dic: inout [String: Any?], _ dic2:[String : Any?]) {
        dic.merge(dic2, uniquingKeysWith: { $1 ?? $0 })
    }
    
    /// dic에 있는 key인지 체크해서 값 merge
    static func mergeKeyCheck(_ dic: inout [String: Any?], _ dic2:[String : Any?]) {
        let dic_keys = dic.keys
        let dic2 = dic2.filter({ dic_keys.contains($0.key) })
        dic.merge(dic2, uniquingKeysWith: { $1 ?? $0 })
    }
    
    static func optionalBinding(_ arr_kv:[(String, Any?)]) -> [(String, Any)] {
        arr_kv.compactMap({
            if let value = $0.1 {
                return ($0.0, value)
            }
            return nil
        })
    }
    
    static func StringRepresentation(_ value:Any?) -> Any {
        switch(value) {
            case let s as String:
                return "\"" + s + "\""
            case let dt as Date:
                return "\"" + String(describing: dt) + "\""
            case let number as NSNumber:
                return number
            default:
                return String(describing: value)
        }
//        return String(describing: value)
    }
}

//public struct DicDataKV {
//    var key:String
//    var value:Any?
//    var validVal:DicDataKV? { value == nil ? nil : DicDataKV(key: key, value: value!) }
//}
//public typealias DicDataProperty = (key:String, value:Any?)

// The Swift Programming Language
// https://docs.swift.org/swift-book

/// Wrap up the stored properties of the given type in a dictionary turning them into computed properties.
///
/// This macro composes two different kinds of macro expansion:
///   * Member-attribute macro expansion, to put `DicDataPropertyMacro` macro on all stored properties of the type it is attached to.
///   * Member macro expansion, to add a `_dicData` property with the actual dictionary, an initializer with a dictionarry, as well as a read-only property to access the backed dictionary.
//@attached(member, names: named(_dicData), named(rawDictionary), named(init(_:)))

/* DictionaryRepresentable >
 var rawDictionary: [String: Any] { get }
 init(_ dic: [String: Any]?)
*/
//@attached(member, names: named(rawDictionary), named(init(_:)))
//////@attached(member, names: named(_dicData), named(rawDictionary), named(bind(_:)), named(init(_:)), named(defaultValue))
//@attached(member, names: named(_dicData), named(defaultValue), named(bind(_:)))
//@attached(member, names: named(getKV))
//@attached(member, names: named(rawDictionary), named(init(_:)), named(_dicData), named(defaultValue), named(bind(_:)), named(getKV), named(getKVDic), named(optionalBinding(_:)), named(print))
@attached(member, names: named(rawDictionary), named(init(_:)), named(_dicData), named(bound(_:)), named(mergeBase(_:)), named(getKV), named(getKTV), named(getValidKV), named(getKVDic), named(print))
@attached(extension, conformances: DictionaryRepresentable)
@attached(memberAttribute)
public macro DicData() = #externalMacro(module: "DicDataMacros", type: "DicDataMacro")


//@attached(member, names: named(init(_:)), named(defaultValue), named(getKV))
@attached(member, names: named(init(_:)), named(mergeBase(_:)), named(getKV), named(getKTV), named(getValidKV), named(getKVDic), named(print))
@attached(memberAttribute)
public macro DicDataSub() = #externalMacro(module: "DicDataMacros", type: "DicDataSubMacro")

/// Getter / Setter
@attached(accessor)
public macro DicDataProperty() =
    #externalMacro(module: "DicDataMacros", type: "DicDataPropertyMacro")

/// `@DicData` with an option.
///
/// Specify `key` to customize a key in the dictionary.
@attached(accessor)
public macro DicDataProperty(_ key: String) =
    #externalMacro(module: "DicDataMacros", type: "DicDataPropertyMacro")

/// `@DicData` with an option.
///
/// Specify `key` to customize a key in the dictionary.
@attached(accessor)
public macro DicDataPropertyDic(_ key: String) =
    #externalMacro(module: "DicDataMacros", type: "DicDataPropertyDicMacro")

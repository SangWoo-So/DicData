import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

// Macro implementations build for the host, so the corresponding module is not available when cross-compiling. Cross-compiled tests may still make use of the macro itself in end-to-end tests.
//#if canImport(DicDataMacros)
//import DicDataMacros
//
//let testMacros: [String: Macro.Type] = [
//    "stringify": StringifyMacro.self,
//]
//#endif

//final class DicDataTests: XCTestCase {
//    func testMacro() throws {
//        #if canImport(DicDataMacros)
//        assertMacroExpansion(
//            """
//            #stringify(a + b)
//            """,
//            expandedSource: """
//            (a + b, "a + b")
//            """,
//            macros: testMacros
//        )
//        #else
//        throw XCTSkip("macros are only supported when running tests for the host platform")
//        #endif
//    }
//
//    func testMacroWithStringLiteral() throws {
//        #if canImport(DicDataMacros)
//        assertMacroExpansion(
//            #"""
//            #stringify("Hello, \(name)")
//            """#,
//            expandedSource: #"""
//            ("Hello, \(name)", #""Hello, \(name)""#)
//            """#,
//            macros: testMacros
//        )
//        #else
//        throw XCTSkip("macros are only supported when running tests for the host platform")
//        #endif
//    }
//}

#if canImport(DicDataMacros)
import DicDataMacros
import DicData
//final class DicDataTests2: XCTestCase {
//    func test() throws {
//        
//        let a = 17
//        let b = 25
//
//        let (result, code) = #stringify(a + b)
//        print(result, "=", code) // Output: (evaluated_value_of_a_plus_b, "a + b")
//    }
//}
//
//@DicData
//struct ExPerson {
//    var val:Int = 0
//    var k:Int?
//}

//class T {
//    static func main() {
//        let ex = ExPerson.init(["val": 3])
//        print(ex.val)
//    }
//}

@DicData
struct ExPerson {
    var val:Int = 1
    var k:Int?
}

final class DicDataTest3: XCTestCase {
    
    
    func test() throws {
        
        var ex = ExPerson(["val": 3])
        print(ex)
        ex.val = 5
        print(ex)
        
//        var ex1 = ExPerson()
////        ExPerson
//        print(ex1)
    }
//    func test2() throws {
//        assertMacroExpansion(
//        """
//        @DicData
//        struct Person {
//            var a:Int = 1
//        }
//        """
//        , expandedSource:
//        """
//        struct Person {
//            @DicDataProperty
//            var a:Int = 1
//        
//            private var _dicData: [String: Any] = [:]
//        
//            var rawDictionary: [String: Any] {
//                self._dicData
//            }
//        
//            init(_ dic: [String: Any]) {
//                self._dicData = dic
//            }
//        }
//        
//        extension Person : DictionaryRepresentable {
//        }
//        """
//        , macros: ["DicData": DicDataMacro.self])
//    }
//    
//    func test2() throws {
//        assertMacroExpansion(
//        """
//        @DicData
//        public class Person : NSObject, DictionaryRepresentable {
//        }
//        """
//        , expandedSource:
//        """
//        public class Person : NSObject, DictionaryRepresentable {
//
//            private var _dicData: [String: Any] = [:]
//        
//            public var rawDictionary: [String: Any] {
//                self._dicData
//            }
//        
//            public init(_ dic: [String: Any]) {
//                self._dicData = dic
//            }
//        }
//        """
//        , macros: ["DicData": DicDataMacro.self])
//    }
    
//    func test3() throws {
//        assertMacroExpansion(
//        """
//        @DicData
//        public class Person : NSObject {
//        }
//        """
//        , expandedSource:
//        """
//        public class Person : NSObject {
//
//            private var _dicData: [String: Any]
//        
//            public init(_ dic: [String: Any]) {
//                self._dicData = dic
//            }
//        }
//        
//        extension Person : DictionaryRepresentable {
//        }
//        """
//        , macros: ["DicData": DicDataMacro.self])
//    }
    
    func test4() throws {
        assertMacroExpansion(
        """
        @DicData
        public class Person : NSObject, DictionaryRepresentable {
        }
        """
        , expandedSource:
        """
        public class Person : NSObject, DictionaryRepresentable {

            private var _dicData: [String: Any] = [:]
        
            public var rawDictionary: [String: Any] {
                self._dicData
            }
        
            public init(_ dic: [String: Any]) {
                self._dicData = dic
            }
        }
        """
        , macros: ["DicData": DicDataMacro.self])
    }
}
#endif

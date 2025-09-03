////import DicData
////
////let a = 17
////let b = 25
////
////let (result, code) = #stringify(a + b)
////
////print("The value \(result) was produced by the code \"\(code)\"")
//
//import Foundation
//import DicData
////import DicDataMacros
//
////@DicData
////public class PROC_DATA : NSObject {
////}
////
////@DicDataSub
////class MENU : PROC_DATA {
////    var a:Int = 0
////}
////
////let a = MENU()
////let b = MENU(["a" : 3])
////print(a.rawDictionary, b.rawDictionary)
//
////
////@DicData
////public class PROC_DATA : NSObject {
////    var a:Int = 0
////    var dd:Date? = nil
////}
////
////@DicDataSub
////class MENU : PROC_DATA {
////    var b:Int = 0
////    
////    fileprivate var c:Int = 0
////    var d:Date? = nil
////    
////    private var localDic = [String:Any]()
////    @DicDataPropertyDic("localDic")
////    var e:Int = 0
////    
////    var s:[String] = []
////    
////    
//////    private static func defaultValue2() -> [String: Any] {
//////        let defValue = ["b": 0, "c": 0, "d": nil, "s": []]
//////        let tmp = ["b": 0, "c": 0, "d": nil, "s": []].compactMap({
//////                if let value = $0.value {
//////                    return ($0.key, value)
//////                }
//////                return nil
//////            })
//////        
//////    }
//////    func defaultValue(){
//////        
//////    }
////}
////
//////let a = MENU()
//////let b = MENU(["a" : 3])
//////let c = MENU(["b" : 3])
//////let d = MENU(["b" : 3, "c": 4])
////////d.c
//////print(a.print(), b.print(), c.print(), d.print())
////
////let base = PROC_DATA(["dd":Date()])
////print(base.print())
////base.dd = Date()
////print(base.print())
//////let a = MENU()
//////let b = MENU(["a" : 3])
//////print(a.print(), b.print())
//////print("-------")
//////a.bound(b)
//////print(a.print(), b.print())
//////print("-------")
//////b.c = 100
//////print(a.print(), b.print())
//////b.d = Date()
//////print("-------")
//////print(a.print(), b.print())
////
//////@DicData
//////struct StructData {
//////    var b:Int?
//////}
//////
//////@DicData
//////struct S {
//////    var c:Date?
//////}
//////
//////var a = StructData()
//////print(a)
//////a.b = 30
//////print(a)
//////a.bound(["b":50])
//////print(a)
//////print("-----")
//////var s = S()
////////s.c = Date()
//////print(s)
//////s.bound(["c":Date()])
//////print(s)
//
//
//@DicData
//public class PROC_DATA : NSObject {
//    var a:Int = 0
//    var dd:Date? = nil
//}
//
//let proc = PROC_DATA()
//print(proc.print())
//proc.dd = Date()
//print(proc.print())
////proc.a =

import Foundation
import DicData

@DicData
class PROC_DATA : NSObject {
//    required override init() {
//        super.init()
//    }
}

@DicDataSub
class OUTPUT : PROC_DATA {
    var p2:Int = -1
    var p3:String = ""
    var p4:Date?
//    required init() {
//        super.init()
//    }
}

func dicTest(){
    let data = OUTPUT()
    data.bound(["p2":3])
    
    print(data.print())
}
dicTest()

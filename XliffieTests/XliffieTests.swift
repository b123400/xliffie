//
//  XliffieTests.swift
//  XliffieTests
//
//  Created by b123400 on 5/1/15.
//  Copyright (c) 2015 b123400. All rights reserved.
//

import Cocoa
import XCTest
@testable import Xliffie

// These tests pin the behaviour of classes being migrated from Objective-C to Swift.
// They must pass both before and after a class is migrated.

class XliffieTests: XCTestCase {

    func testBatch() {
        let arr: [Any] = [1, 2, 3, 4, 5]
        var i = 0
        let result = Utilities.batch(arr, limit: 2) { items in
            defer { i += 1 }
            switch i {
            case 0:
                XCTAssertEqual(items as NSArray, [1, 2] as NSArray, "first batch")
                return "a"
            case 1:
                XCTAssertEqual(items as NSArray, [3, 4] as NSArray, "second batch")
                return "b"
            case 2:
                XCTAssertEqual(items as NSArray, [5] as NSArray, "third batch")
                return "c"
            default:
                return "d"
            }
        }
        XCTAssertEqual(result as NSArray, ["a", "b", "c"] as NSArray, "result")
    }

    func testDetectCaseDetection() {
        XCTAssertEqual(Utilities.detectFormat(of: "Hello"), .initialUpper)
        XCTAssertEqual(Utilities.detectFormat(of: "hello"), .allLower)
        XCTAssertEqual(Utilities.detectFormat(of: "HELLO"), .allUpper)
    }

    func testStringFormatApply() {
        XCTAssertEqual(Utilities.applyFormat(.allLower, to: "heLLo"), "hello")
        XCTAssertEqual(Utilities.applyFormat(.allUpper, to: "heLLo"), "HELLO")
        XCTAssertEqual(Utilities.applyFormat(.initialUpper, to: "heLLo"), "Hello")
    }
}

class LanguageSetTests: XCTestCase {

    func testSubLanguagesStartEmptyAndAreMutable() {
        let set = LanguageSet()
        XCTAssertEqual(set.subLanguages.count, 0)

        set.mainLanguage = "zh_Hant"
        set.subLanguages.add("zh_Hant_HK")
        set.subLanguages.add("zh_Hant_TW")

        XCTAssertEqual(set.mainLanguage, "zh_Hant")
        XCTAssertEqual(set.subLanguages, ["zh_Hant_HK", "zh_Hant_TW"] as NSMutableArray)
    }

    func testEachSetHasItsOwnSubLanguages() {
        let a = LanguageSet()
        let b = LanguageSet()
        a.subLanguages.add("en_GB")
        XCTAssertEqual(b.subLanguages.count, 0)
    }
}

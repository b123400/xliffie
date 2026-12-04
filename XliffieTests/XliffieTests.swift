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

class UtilitiesTests: XCTestCase {

    func testBatchWithEmptyInputNeverCallsBack() {
        var calls = 0
        let result = Utilities.batch([], limit: 3) { _ in
            calls += 1
            return "x"
        }
        XCTAssertEqual(calls, 0)
        XCTAssertEqual(result.count, 0)
    }

    func testBatchWithLimitLargerThanInput() {
        let result = Utilities.batch([1, 2, 3], limit: 999) { items in items.count }
        XCTAssertEqual(result as NSArray, [3] as NSArray)
    }

    func testBatchWithExactMultipleOfLimit() {
        let result = Utilities.batch([1, 2, 3, 4], limit: 2) { items in items as NSArray }
        XCTAssertEqual(result as NSArray, [[1, 2], [3, 4]] as NSArray)
    }

    func testDetectFormat() {
        XCTAssertEqual(Utilities.detectFormat(of: ""), .unknown)
        XCTAssertEqual(Utilities.detectFormat(of: "A"), .unknown)
        XCTAssertEqual(Utilities.detectFormat(of: "Hi"), .unknown, "two characters or fewer is unknown")
        XCTAssertEqual(Utilities.detectFormat(of: "Abc"), .initialUpper)
        XCTAssertEqual(Utilities.detectFormat(of: "Hello World"), .initialUpper)
        XCTAssertEqual(Utilities.detectFormat(of: "Hello\nWorld"), .initialUpper)
        XCTAssertEqual(Utilities.detectFormat(of: "   "), .initialUpper, "whitespace only")
        XCTAssertEqual(Utilities.detectFormat(of: "ABC"), .allUpper)
        XCTAssertEqual(Utilities.detectFormat(of: "HELLO WORLD"), .allUpper)
        XCTAssertEqual(Utilities.detectFormat(of: "ÉCOLE"), .allUpper)
        XCTAssertEqual(Utilities.detectFormat(of: "hello world"), .allLower)
        XCTAssertEqual(Utilities.detectFormat(of: "hello World"), .unknown)
        XCTAssertEqual(Utilities.detectFormat(of: "A b"), .unknown)
        XCTAssertEqual(Utilities.detectFormat(of: "HI!"), .unknown)
        XCTAssertEqual(Utilities.detectFormat(of: "abc 123"), .unknown)
        XCTAssertEqual(Utilities.detectFormat(of: "日本語"), .unknown)
    }

    func testApplyFormat() {
        XCTAssertEqual(Utilities.applyFormat(.initialUpper, to: "hello wORLD"), "Hello World")
        XCTAssertEqual(Utilities.applyFormat(.unknown, to: "heLLo"), "heLLo")
        XCTAssertEqual(Utilities.applyFormat(.allUpper, to: "straße"), "STRASSE")
    }

    func testApplyFormatOfString() {
        XCTAssertEqual(Utilities.applyFormat(ofString: "Hello", to: "world"), "World")
        XCTAssertEqual(Utilities.applyFormat(ofString: "HELLO", to: "world"), "WORLD")
        XCTAssertEqual(Utilities.applyFormat(ofString: "hello", to: "WORLD"), "world")
        XCTAssertEqual(Utilities.applyFormat(ofString: "ab", to: "wORld"), "wORld")
    }

    func testStringForDevice() {
        XCTAssertEqual(Utilities.string(forDevice: "iphone"), "􀟜 iPhone")
        XCTAssertEqual(Utilities.string(forDevice: "mac"), "􀙗 Mac")
        XCTAssertEqual(Utilities.string(forDevice: "appletv"), "􀡴 Apple TV")
        XCTAssertEqual(Utilities.string(forDevice: "applevision"), "Apple Vision")
        XCTAssertEqual(Utilities.string(forDevice: "applewatch"), "􀟤 Apple Watch")
        XCTAssertEqual(Utilities.string(forDevice: "ipad"), "􀟠 iPad")
        XCTAssertEqual(Utilities.string(forDevice: "ipod"), "􀢺 iPod")
        XCTAssertNil(Utilities.string(forDevice: "watch"))
        XCTAssertNil(Utilities.string(forDevice: "iPhone"), "case sensitive")
    }

    func testDisplayNameForLocaleIdentifier() {
        XCTAssertNil(Utilities.displayName(forLocaleIdentifier: nil))
        XCTAssertEqual(Utilities.displayName(forLocaleIdentifier: "en"),
                       (Locale.current as NSLocale).displayName(forKey: .identifier, value: "en"))
        XCTAssertEqual(Utilities.displayName(forLocaleIdentifier: "zh_Hant_HK"),
                       (Locale.current as NSLocale).displayName(forKey: .identifier, value: "zh_Hant_HK"))
    }

    func testFallbacksWithLocale() {
        XCTAssertEqual(Utilities.fallbacks(withLocale: nil), [])
        XCTAssertEqual(Utilities.fallbacks(withLocale: ""), [""])
        XCTAssertEqual(Utilities.fallbacks(withLocale: "en"), ["en"])
        XCTAssertEqual(Utilities.fallbacks(withLocale: "en-US"), ["en-US", "en"])
        XCTAssertEqual(Utilities.fallbacks(withLocale: "zh_Hant_HK"), ["zh_Hant_HK", "zh_Hant", "zh"])
        XCTAssertEqual(Utilities.fallbacks(withLocale: "a-b_c"), ["a-b_c", "a-b", "a"])
        XCTAssertEqual(Utilities.fallbacks(withLocale: "_x"), ["_x", ""])
    }

    private class MenuTarget: NSObject {
        @objc func pick(_ sender: Any?) {}
    }

    func testRefillMenu() {
        let target = MenuTarget()
        let action = #selector(MenuTarget.pick(_:))
        let menu = NSMenu()
        menu.addItem(withTitle: "old item", action: nil, keyEquivalent: "")

        Utilities.refillMenu(menu, withAllAvailableLocalesWithTarget: target, action: action)

        XCTAssertFalse(menu.items.contains { $0.title == "old item" }, "existing items are removed")

        var items = menu.items
        let preferred = NSLocale.preferredLanguages
        if !preferred.isEmpty {
            // preferred languages first, in order, then a separator
            for (i, identifier) in preferred.enumerated() {
                XCTAssertEqual(items[i].representedObject as? String, identifier)
                XCTAssertEqual(items[i].title, Utilities.displayName(forLocaleIdentifier: identifier))
                XCTAssertEqual(items[i].action, action)
                XCTAssertTrue(items[i].target === target)
            }
            XCTAssertTrue(items[preferred.count].isSeparatorItem)
            items.removeFirst(preferred.count + 1)
        }

        var seen: [String] = []
        var previousTitle: String?
        for item in items {
            XCTAssertEqual(item.action, action)
            XCTAssertTrue(item.target === target)
            let main = item.representedObject as! String
            XCTAssertEqual(item.title, Utilities.displayName(forLocaleIdentifier: main))
            if let previousTitle = previousTitle {
                XCTAssertNotEqual((previousTitle as NSString).compare(item.title), .orderedDescending, "sorted by name")
            }
            previousTitle = item.title
            seen.append(main)

            guard let submenu = item.submenu else { continue }
            // the main language is repeated as the first entry of its sub menu
            XCTAssertEqual(submenu.items.first?.representedObject as? String, main)
            XCTAssertEqual(submenu.items.first?.title, item.title)
            let mainCode = (NSLocale(localeIdentifier: main)).object(forKey: .languageCode) as? String
            for subItem in submenu.items.dropFirst() {
                let sub = subItem.representedObject as! String
                XCTAssertEqual(subItem.title, Utilities.displayName(forLocaleIdentifier: sub))
                XCTAssertEqual(subItem.action, action)
                XCTAssertTrue(subItem.target === target)
                XCTAssertEqual((NSLocale(localeIdentifier: sub)).object(forKey: .languageCode) as? String, mainCode)
                seen.append(sub)
            }
        }
        // every available locale shows up exactly once
        XCTAssertEqual(seen.count, NSLocale.availableLocaleIdentifiers.count)
        XCTAssertEqual(Set(seen), Set(NSLocale.availableLocaleIdentifiers))
    }
}

class PanguTests: XCTestCase {

    func testSpacing() {
        let cases: [(String, String)] = [
            ("當你凝視著bug，bug也凝視著你", "當你凝視著 bug，bug 也凝視著你"),
            ("與PM2.5相關", "與 PM2.5 相關"),
            ("中文abc中文", "中文 abc 中文"),
            ("abc中文abc", "abc 中文 abc"),
            ("ひらがなとカタカナとABC", "ひらがなとカタカナと ABC"),
            ("ㄅㄆㄇabc", "ㄅㄆㄇ abc"),
            ("前面\"中文\"後面", "前面 \"中文\" 後面"),
            ("前面'中文'後面", "前面 '中文' 後面"),
            ("前面(中文)後面", "前面 (中文) 後面"),
            ("前面(abc)後面", "前面 (abc) 後面"),
            ("前面[123]後面", "前面 [123] 後面"),
            ("前面{abc}後面", "前面 {abc} 後面"),
            ("中文(abc)", "中文 (abc)"),
            ("(abc)中文", "(abc) 中文"),
            ("前面<abc>後面", "前面 <abc> 後面"),
            ("前面#H2G2後面", "前面 #H2G2 後面"),
            ("前面#標籤後面", "前面 #標籤後面"),
            ("前面H2G2#後面", "前面 H2G2# 後面"),
            ("前面%後面", "前面 % 後面"),
            ("前面100%後面", "前面 100% 後面"),
            ("前面$後面", "前面 $ 後面"),
            ("前面/後面", "前面 / 後面"),
            ("前面?後面", "前面? 後面"),
            ("前面: 後面", "前面: 後面"),
            ("前面@後面", "前面 @後面"),
            ("plain english text", "plain english text"),
            ("已經有 空格 的 text", "已經有 空格 的 text"),
        ]
        for (input, expected) in cases {
            XCTAssertEqual(NSString.spacing(input), expected, input)
        }
    }

    func testSpacingEmptyString() {
        XCTAssertEqual(NSString.spacing(""), "")
    }
}

class GlossarySearchRowTests: XCTestCase {

    private func row(_ source: String, _ target: String, _ bundlePath: String) -> GlossarySearchRow {
        let r = GlossarySearchRow()
        r.source = source
        r.target = target
        r.bundlePath = bundlePath
        return r
    }

    func testEquality() {
        XCTAssertEqual(row("a", "b", "c"), row("a", "b", "c"))
        XCTAssertNotEqual(row("a", "b", "c"), row("x", "b", "c"))
        XCTAssertNotEqual(row("a", "b", "c"), row("a", "x", "c"))
        XCTAssertNotEqual(row("a", "b", "c"), row("a", "b", "x"))
        XCTAssertFalse(row("a", "b", "c").isEqual("a"))
        XCTAssertFalse(row("a", "b", "c").isEqual(nil))
        // unset properties are nil, and nil is never equal to nil (Objective-C messaging semantics)
        XCTAssertNotEqual(GlossarySearchRow(), GlossarySearchRow())
    }

    func testHash() {
        let expected = ("a" as NSString).hash ^ ("b" as NSString).hash ^ ("c" as NSString).hash
        XCTAssertEqual(row("a", "b", "c").hash, expected)
        XCTAssertEqual(GlossarySearchRow().hash, 0)
    }

    func testCopy() {
        let original = row("a", "b", "c")
        let copy = original.copy() as! GlossarySearchRow
        XCTAssertFalse(copy === original)
        XCTAssertEqual(copy, original)
        XCTAssertEqual(copy.source, "a")
        XCTAssertEqual(copy.target, "b")
        XCTAssertEqual(copy.bundlePath, "c")
    }

    func testDescription() {
        XCTAssertEqual(row("a", "b", "c").description, "GlossarySearchRow, source = a target = b, bundlePath = c")
        XCTAssertEqual(GlossarySearchRow().description, "GlossarySearchRow, source = (null) target = (null), bundlePath = (null)")
    }

    func testWorksAsSetMember() {
        let set = NSMutableSet()
        set.add(row("a", "b", "c"))
        set.add(row("a", "b", "c"))
        set.add(row("a", "b", "d"))
        XCTAssertEqual(set.count, 2)
    }
}

class GlossaryReverseSearchResultTests: XCTestCase {

    private func result(_ source: String, _ bundlePath: String) -> GlossaryReverseSearchResult {
        let r = GlossaryReverseSearchResult()
        r.source = source
        r.bundlePath = bundlePath
        return r
    }

    func testEquality() {
        XCTAssertEqual(result("a", "b"), result("a", "b"))
        XCTAssertNotEqual(result("a", "b"), result("x", "b"))
        XCTAssertNotEqual(result("a", "b"), result("a", "x"))
        XCTAssertFalse(result("a", "b").isEqual("a"))
        XCTAssertFalse(result("a", "b").isEqual(nil))
        // unset properties are nil, and nil is never equal to nil (Objective-C messaging semantics)
        XCTAssertNotEqual(GlossaryReverseSearchResult(), GlossaryReverseSearchResult())
    }

    func testHash() {
        XCTAssertEqual(result("a", "b").hash, ("a" as NSString).hash ^ ("b" as NSString).hash)
        XCTAssertEqual(GlossaryReverseSearchResult().hash, 0)
    }

    func testCopy() {
        let original = result("a", "b")
        let copy = original.copy() as! GlossaryReverseSearchResult
        XCTAssertFalse(copy === original)
        XCTAssertEqual(copy, original)
        XCTAssertEqual(copy.source, "a")
        XCTAssertEqual(copy.bundlePath, "b")
    }

    func testDescription() {
        XCTAssertEqual(result("a", "b").description, "GlossaryReverseSearchResult, source = a, bundlePath = b")
        XCTAssertEqual(GlossaryReverseSearchResult().description, "GlossaryReverseSearchResult, source = (null), bundlePath = (null)")
    }

    func testWorksAsDictionaryKey() {
        // GlossaryDatabase keys an NSMutableDictionary with these
        let dict = NSMutableDictionary()
        dict[result("a", "b")] = "first"
        dict[result("a", "b")] = "second"
        dict[result("a", "c")] = "third"
        XCTAssertEqual(dict.count, 2)
        XCTAssertEqual(dict[result("a", "b")] as? String, "second")
    }
}

class GlossarySearchResultTests: XCTestCase {

    func testStartsEmpty() {
        let r = GlossarySearchResult()
        XCTAssertEqual(r.bundlePaths(), [])
        XCTAssertEqual(r.bundlePathCount(), 0)
        XCTAssertEqual(r.bundlePathSet.count, 0)
    }

    func testAddBundlePathKeepsOrderAndSkipsDuplicates() {
        let r = GlossarySearchResult()
        r.addBundlePath("b")
        r.addBundlePath("a")
        r.addBundlePath("b")
        XCTAssertEqual(r.bundlePaths(), ["b", "a"])
        XCTAssertEqual(r.bundlePathCount(), 2)
        XCTAssertTrue(r.bundlePathSet.contains("a"))
    }

    func testBundlePathCountIsKeyValueCodable() {
        // GlossarySearchResults sorts on this key with an NSSortDescriptor
        let r = GlossarySearchResult()
        r.addBundlePath("a")
        r.addBundlePath("b")
        XCTAssertEqual(r.value(forKey: "bundlePathCount") as? NSNumber, 2)
    }

    func testDescription() {
        let r = GlossarySearchResult()
        r.target = "T"
        r.addBundlePath("a")
        r.addBundlePath("b")
        XCTAssertEqual(r.description, "GlossarySearchResult, target = T, bundlePath = \((["a", "b"] as NSArray).description)")
    }
}

class GlossarySearchResultsTests: XCTestCase {

    // `target` is non-optional in Objective-C but optional in Swift; this compiles against both.
    private func target(_ r: GlossarySearchResult) -> String {
        return (r.target as String?) ?? "(null)"
    }

    private func summary(_ results: [GlossarySearchResult]) -> [String] {
        return results.map { "\(target($0)) \($0.bundlePaths())" }
    }

    func testTargetCaseFollowsSource() {
        let results = GlossarySearchResults()
        results.addResult(withSource: "Hello", target: "world", bundlePath: "a")
        XCTAssertEqual(summary(results.targets(withSource: "hello")), ["World [\"a\"]"])
    }

    func testLookupIgnoresCaseAndSurroundingWhitespace() {
        let results = GlossarySearchResults()
        results.addResult(withSource: "HELLO", target: "World", bundlePath: "a")
        XCTAssertEqual(summary(results.targets(withSource: "  Hello \n")), ["WORLD [\"a\"]"])
    }

    func testUnknownSourceGivesNoResults() {
        let results = GlossarySearchResults()
        results.addResult(withSource: "hello", target: "world", bundlePath: "a")
        XCTAssertEqual(results.targets(withSource: "bye").count, 0)
    }

    func testSameTargetCollectsBundlePaths() {
        let results = GlossarySearchResults()
        results.addResult(withSource: "hello", target: "world", bundlePath: "a")
        results.addResult(withSource: "hello", target: "world", bundlePath: "b")
        results.addResult(withSource: "hello", target: "world", bundlePath: "a")
        XCTAssertEqual(summary(results.targets(withSource: "hello")), ["world [\"a\", \"b\"]"])
    }

    func testSourcesDifferingOnlyInCaseShareTargets() {
        let results = GlossarySearchResults()
        results.addResult(withSource: "hello", target: "world", bundlePath: "a")
        results.addResult(withSource: "HELLO", target: "world", bundlePath: "b")
        let targets = results.targets(withSource: "hello").map { target($0) }
        XCTAssertEqual(Set(targets), ["world", "WORLD"])
    }

    func testSortedByBundlePathCountDescending() {
        let results = GlossarySearchResults()
        results.addResult(withSource: "hello", target: "one", bundlePath: "a")
        results.addResult(withSource: "hello", target: "three", bundlePath: "a")
        results.addResult(withSource: "hello", target: "three", bundlePath: "b")
        results.addResult(withSource: "hello", target: "three", bundlePath: "c")
        results.addResult(withSource: "hello", target: "two", bundlePath: "a")
        results.addResult(withSource: "hello", target: "two", bundlePath: "b")
        XCTAssertEqual(results.targets(withSource: "hello").map { target($0) }, ["three", "two", "one"])
    }

    func testAddSearchResults() {
        func row(_ source: String, _ target: String, _ bundlePath: String) -> GlossarySearchRow {
            let r = GlossarySearchRow()
            r.source = source
            r.target = target
            r.bundlePath = bundlePath
            return r
        }
        let results = GlossarySearchResults()
        results.addSearchResults([row("Hello", "world", "a"), row("hello", "World", "b"), row("bye", "ciao", "c")])
        XCTAssertEqual(summary(results.targets(withSource: "hello")).sorted(), ["World [\"a\"]", "world [\"b\"]"])
        XCTAssertEqual(summary(results.targets(withSource: "bye")), ["ciao [\"c\"]"])
    }
}

class FileIconTests: XCTestCase {

    private func check(_ path: String, file: StaticString = #file, line: UInt = #line) {
        let s = NSAttributedString.attributedString(withFileIcon: path)
        // icon attachment, a space, then the path
        XCTAssertEqual(s.string, "\u{FFFC} " + path, file: file, line: line)
        let attachment = s.attribute(.attachment, at: 0, effectiveRange: nil) as? NSTextAttachment
        XCTAssertNotNil(attachment?.image, file: file, line: line)
        XCTAssertEqual(attachment?.bounds, CGRect(x: 0, y: -3, width: 16, height: 16), file: file, line: line)
        XCTAssertNil(s.attribute(.attachment, at: 1, effectiveRange: nil), file: file, line: line)
    }

    func testFileWithExtension() {
        check("en.lproj/Main.storyboard")
    }

    func testFileWithoutExtension() {
        check("Makefile")
    }
}

class SystemImageTests: XCTestCase {

    func testSystemSymbol() {
        let image = NSImage.systemImage(withFallbackNamed: "gear")
        XCTAssertNotNil(image)
        XCTAssertEqual(image?.size, NSImage(systemSymbolName: "gear", accessibilityDescription: nil)?.size)
    }

    func testFallsBackToNamedImage() {
        // "Pangu" is in the app's asset catalog and is not an SF Symbol
        XCTAssertNil(NSImage(systemSymbolName: "Pangu", accessibilityDescription: nil))
        let image = NSImage.systemImage(withFallbackNamed: "Pangu")
        XCTAssertNotNil(image)
        XCTAssertTrue(image === NSImage(named: "Pangu"))
    }

    func testUnknownNameGivesNil() {
        XCTAssertNil(NSImage.systemImage(withFallbackNamed: "no.such.image.xliffie"))
    }

    func testTintedImagePaintsOnlyOpaquePixels() {
        // left half opaque black, right half transparent
        let base = NSImage(size: NSSize(width: 4, height: 4), flipped: false) { _ in
            NSColor.black.setFill()
            NSRect(x: 0, y: 0, width: 2, height: 4).fill()
            return true
        }
        let tinted = base.tintedImage(with: .red)
        XCTAssertEqual(tinted.size, base.size)

        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 4, pixelsHigh: 4,
                                   bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                   colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        tinted.draw(in: NSRect(x: 0, y: 0, width: 4, height: 4))
        NSGraphicsContext.restoreGraphicsState()

        let left = rep.colorAt(x: 0, y: 1)!.usingColorSpace(.deviceRGB)!
        XCTAssertGreaterThan(left.redComponent, 0.8)
        XCTAssertLessThan(left.greenComponent, 0.2)
        XCTAssertLessThan(left.blueComponent, 0.2)
        XCTAssertGreaterThan(left.alphaComponent, 0.9)

        let right = rep.colorAt(x: 3, y: 1)!
        XCTAssertLessThan(right.alphaComponent, 0.1)
    }
}

class SuggestionTests: XCTestCase {

    // Suggestion uses NSLocalizedString, which reads the app's (main bundle's) strings.
    private func localized(_ key: String) -> String {
        return Bundle.main.localizedString(forKey: key, value: nil, table: nil)
    }

    func testDefaults() {
        let s = Suggestion()
        XCTAssertEqual(s.source, .glossary)
        XCTAssertEqual(s.appleGlossaryHitCount, 0)
    }

    func testGlossary() {
        let s = Suggestion()
        s.source = .glossary
        XCTAssertEqual(s.stringForDisplay()?.string, localized("From 📚Glossary"))
    }

    func testAppleGlossary() {
        let s = Suggestion()
        s.source = .appleGlossary
        s.appleGlossaryHitCount = 3
        XCTAssertEqual(s.stringForDisplay()?.string, String(format: localized("From  Apple Glossary (%ld)"), 3))
    }

    func testCustomGlossary() {
        let s = Suggestion()
        s.source = .customGlossary
        XCTAssertEqual(s.stringForDisplay()?.string, localized("From 📖Custom Glossary"))
    }

    func testFile() {
        let file = File()
        file.original = "en.lproj/Main.storyboard"
        let s = Suggestion()
        s.source = .file
        s.sourceFile = file

        let display = s.stringForDisplay()
        let expected = NSMutableAttributedString(string: localized("From %@"))
        expected.replaceCharacters(in: (expected.string as NSString).range(of: "%@"),
                                   with: NSAttributedString.attributedString(withFileIcon: file.original))
        XCTAssertEqual(display?.string, expected.string)
        let iconIndex = (display!.string as NSString).range(of: "\u{FFFC}").location
        XCTAssertNotEqual(iconIndex, NSNotFound)
        XCTAssertTrue(display?.attribute(.attachment, at: iconIndex, effectiveRange: nil) is NSTextAttachment)
    }

    func testFileWithoutSourceFileGivesNil() {
        let s = Suggestion()
        s.source = .file
        XCTAssertNil(s.stringForDisplay())
    }
}

class GlossaryFileRowTests: XCTestCase {

    func testHoldsFileAndRows() {
        let file = File()
        let row = GlossaryRow()
        let fileRow = GlossaryFileRow()
        fileRow.file = file
        fileRow.rows = [row]
        XCTAssertTrue(fileRow.file === file)
        XCTAssertEqual(fileRow.rows.count, 1)
        XCTAssertTrue(fileRow.rows[0] === row)
    }
}

class GlossaryRowTests: XCTestCase {

    func testDefaultsAndProperties() {
        let row = GlossaryRow()
        XCTAssertFalse(row.shouldApply)

        let pair = TranslationPair()
        row.translationPair = pair
        row.glossary = "翻訳"
        row.shouldApply = true
        XCTAssertTrue(row.translationPair === pair)
        XCTAssertEqual(row.glossary, "翻訳")
        XCTAssertTrue(row.shouldApply)
    }
}

class DocumentTextFinderClientEntryTests: XCTestCase {

    private func pair(id: String, source: String, target: String) -> TranslationPair {
        let xml = "<trans-unit id=\"\(id)\"><source>\(source)</source><target>\(target)</target></trans-unit>"
        return TranslationPair(xmlElement: try! XMLElement(xmlString: xml))
    }

    func testDefaults() {
        let entry = DocumentTextFinderClientEntry()
        XCTAssertEqual(entry.type, .source)
        XCTAssertEqual(entry.range.location, 0)
        XCTAssertEqual(entry.range.length, 0)
    }

    func testRange() {
        let entry = DocumentTextFinderClientEntry()
        entry.range = NSRange(location: 3, length: 4)
        XCTAssertEqual(entry.range.location, 3)
        XCTAssertEqual(entry.range.length, 4)
    }

    func testSource() {
        let entry = DocumentTextFinderClientEntry()
        entry.type = .source
        entry.pair = pair(id: "greeting", source: "Hello %@", target: "Bonjour %@")
        XCTAssertEqual(entry.string(), "Hello %@")
        // format specifiers become attachments
        XCTAssertEqual(entry.attributedString().string, "Hello \u{FFFC}")
    }

    func testSourceWithModifier() {
        let entry = DocumentTextFinderClientEntry()
        entry.type = .source
        entry.pair = pair(id: "items|==|plural.one", source: "%d item", target: "%d élément")
        XCTAssertEqual(entry.string(), "One %d item")
        XCTAssertEqual(entry.attributedString().string, "\u{FFFC} \u{FFFC} item")
    }

    func testTarget() {
        let entry = DocumentTextFinderClientEntry()
        entry.type = .target
        entry.pair = pair(id: "greeting", source: "Hello %@", target: "Bonjour %@")
        XCTAssertEqual(entry.string(), "Bonjour %@")
        XCTAssertEqual(entry.attributedString().string, "Bonjour \u{FFFC}")
    }

    func testPairFallsBackToGroupMainPair() {
        let main = pair(id: "a", source: "A", target: "B")
        let group = TranslationPairGroup()
        group.mainPair = main
        let entry = DocumentTextFinderClientEntry()
        entry.pairGroup = group
        XCTAssertTrue(entry.pair === main)
        XCTAssertEqual(entry.string(), "A")

        let other = pair(id: "b", source: "C", target: "D")
        entry.pair = other
        XCTAssertTrue(entry.pair === other, "an explicit pair wins over the group's")
    }
}

class TranslationPairGroupTests: XCTestCase {

    // A pair whose source text is its trans-unit id, to make the structure easy to read.
    private func pairs(_ ids: [String]) -> [TranslationPair] {
        return ids.map { id in
            let xml = "<trans-unit id=\"\(id)\"><source>\(id)</source></trans-unit>"
            return TranslationPair(xmlElement: try! XMLElement(xmlString: xml))
        }
    }

    // pathName[groupModifierKey]=mainPair{children}, or the source of a bare pair
    private func describe(_ item: Any) -> String {
        if let pair = item as? TranslationPair {
            return pair.source
        }
        let group = item as! TranslationPairGroup
        var s = "\(group.pathName ?? "-")[\(group.groupModifierKey ?? "-")]"
        if let main = group.mainPair {
            s += "=\(main.source!)"
        }
        let children = (group.children as NSArray?) as? [Any] ?? []
        return s + "{" + children.map(describe).joined(separator: ", ") + "}"
    }

    private func groups(_ ids: [String]) -> [Any] {
        return (TranslationPairGroup.groups(withTranslationPairs: pairs(ids)) as NSArray) as! [Any]
    }

    func testPairsWithoutModifiersStayBare() {
        XCTAssertEqual(groups(["a", "b"]).map(describe), ["a", "b"])
    }

    func testPluralLevelIsRemoved() {
        let result = groups(["a", "b|==|plural.one", "b|==|plural.other", "c"])
        XCTAssertEqual(result.map(describe), [
            "a",
            "-[-]{b|==|plural.one, b|==|plural.other}",
            "c",
        ])
        let group = result[1] as! TranslationPairGroup
        XCTAssertEqual(group.transUnitIdWithoutModifiers(), "b")
        XCTAssertEqual(group.stringForSourceColumn() as? String, "b")
    }

    func testDeviceVariants() {
        let result = groups(["d|==|device.iphone", "d|==|device.mac"])
        XCTAssertEqual(result.map(describe), ["-[-]{d|==|device.iphone, d|==|device.mac}"])
    }

    func testDeviceVariantWithPlurals() {
        let result = groups(["e|==|device.iphone.plural.one", "e|==|device.iphone.plural.other", "e|==|device.mac"])
        XCTAssertEqual(result.map(describe), [
            "-[-]{iphone[device]{e|==|device.iphone.plural.one, e|==|device.iphone.plural.other}, e|==|device.mac}",
        ])
        let root = result[0] as! TranslationPairGroup
        XCTAssertEqual(root.transUnitIdWithoutModifiers(), "e")
        XCTAssertEqual(root.stringForSourceColumn() as? String, "e")

        let iphone = root.children[0] as! TranslationPairGroup
        XCTAssertEqual(iphone.stringForSourceColumn() as? String, Utilities.string(forDevice: "iphone"))
    }

    func testSubstitutions() {
        let result = groups(["f", "f|==|substitutions.arg1.plural.one", "f|==|substitutions.arg1.plural.other"])
        XCTAssertEqual(result.map(describe), [
            "-[-]=f{arg1[substitutions]{f|==|substitutions.arg1.plural.one, f|==|substitutions.arg1.plural.other}}",
        ])
        let root = result[0] as! TranslationPairGroup
        XCTAssertEqual((root.stringForSourceColumn() as? NSAttributedString)?.string, "f")

        let arg = root.children[0] as! TranslationPairGroup
        let column = arg.stringForSourceColumn() as? NSAttributedString
        XCTAssertEqual(column?.string, "\u{FFFC}")
        let attachment = column?.attribute(.attachment, at: 0, effectiveRange: nil) as? NSTextAttachment
        let cell = attachment?.attachmentCell as? BRTextAttachmentCell
        XCTAssertEqual(cell?.text, "arg1")
        XCTAssertEqual(cell?.backgroundColor, .systemPurple)
    }

    func testTransUnitIdComesFromMainPair() {
        let group = TranslationPairGroup()
        group.mainPair = pairs(["x|==|plural.one"])[0]
        XCTAssertEqual(group.transUnitIdWithoutModifiers(), "x")
    }
}

class RoundedCornersViewTests: XCTestCase {
    func testRadiusDefaultsTo16() {
        let view = RoundedCornersView(frame: .zero)
        XCTAssertEqual(view.radius, 16)
        view.radius = 4
        XCTAssertEqual(view.radius, 4)
        view.radius = 0
        XCTAssertEqual(view.radius, 16)
    }

    func testBackgroundColorDefaultsToWindowBackground() {
        let view = RoundedCornersView(frame: .zero)
        XCTAssertEqual(view.backgroundColor, NSColor.windowBackgroundColor)
        view.backgroundColor = .red
        XCTAssertEqual(view.backgroundColor, .red)
        view.backgroundColor = nil
        XCTAssertEqual(view.backgroundColor, NSColor.windowBackgroundColor)
    }

    func testDrawsRoundedRect() {
        let view = RoundedCornersView(frame: NSRect(x: 0, y: 0, width: 100, height: 100))
        view.backgroundColor = .red
        let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds)!
        view.cacheDisplay(in: view.bounds, to: rep)
        XCTAssertEqual(rep.colorAt(x: 1, y: 1)?.alphaComponent, 0)
        XCTAssertEqual(rep.colorAt(x: rep.pixelsWide / 2, y: rep.pixelsHigh / 2)?.alphaComponent, 1)
    }

    func testClassNameForInterfaceBuilder() {
        XCTAssertTrue(NSClassFromString("RoundedCornersView") == RoundedCornersView.self)
    }
}

class SuggestionsCellViewTests: XCTestCase {
    func testClassNameForInterfaceBuilder() {
        XCTAssertTrue(NSClassFromString("SuggestionsCellView") == SuggestionsCellView.self)
        XCTAssertTrue(SuggestionsCellView.self.isSubclass(of: NSTableCellView.self))
    }

    func testSecondaryLabelIsWeak() {
        let cell = SuggestionsCellView(frame: .zero)
        autoreleasepool {
            let label = NSTextField(labelWithString: "x")
            cell.secondaryLabel = label
            XCTAssertTrue(cell.secondaryLabel === label)
        }
        XCTAssertNil(cell.value(forKey: "secondaryLabel"))
    }
}

class SuggestionTableViewTests: XCTestCase {
    class Delegate: NSObject, NSTableViewDataSource, NSTableViewDelegate {
        var allow = true
        var askedRows: [Int] = []
        func numberOfRows(in tableView: NSTableView) -> Int { 3 }
        func tableView(_ tableView: NSTableView, shouldSelectRow row: Int) -> Bool {
            askedRows.append(row)
            return allow
        }
    }

    var window: NSWindow!
    var table: SuggestionTableView!
    let delegate = Delegate()

    override func setUp() {
        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 200, height: 200),
                          styleMask: .titled, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        table = SuggestionTableView(frame: NSRect(x: 0, y: 0, width: 200, height: 200))
        table.addTableColumn(NSTableColumn(identifier: NSUserInterfaceItemIdentifier("c")))
        table.dataSource = delegate
        table.delegate = delegate
        window.contentView!.addSubview(table)
        table.reloadData()
    }

    func move(to point: NSPoint) {
        let event = NSEvent.mouseEvent(with: .mouseMoved, location: table.convert(point, to: nil),
                                       modifierFlags: [], timestamp: 0, windowNumber: window.windowNumber,
                                       context: nil, eventNumber: 0, clickCount: 0, pressure: 0)!
        table.mouseMoved(with: event)
    }

    func middle(ofRow row: Int) -> NSPoint {
        let r = table.rect(ofRow: row)
        return NSPoint(x: r.midX, y: r.midY)
    }

    func testMouseMovedSelectsHoveredRow() {
        move(to: middle(ofRow: 1))
        XCTAssertEqual(delegate.askedRows, [1])
        XCTAssertEqual(table.selectedRowIndexes, IndexSet(integer: 1))
        move(to: middle(ofRow: 2))
        XCTAssertEqual(table.selectedRowIndexes, IndexSet(integer: 2))
    }

    func testMouseMovedOutsideRowsClearsSelection() {
        table.selectRowIndexes(IndexSet(integer: 0), byExtendingSelection: false)
        let below = NSPoint(x: 10, y: table.rect(ofRow: 2).maxY + 20)
        move(to: below)
        XCTAssertEqual(delegate.askedRows, [-1])
        XCTAssertEqual(table.selectedRowIndexes, IndexSet())
    }

    func testDelegateCanRefuse() {
        table.selectRowIndexes(IndexSet(integer: 0), byExtendingSelection: false)
        delegate.allow = false
        move(to: middle(ofRow: 1))
        move(to: NSPoint(x: 10, y: table.rect(ofRow: 2).maxY + 20))
        XCTAssertEqual(delegate.askedRows, [1, -1])
        XCTAssertEqual(table.selectedRowIndexes, IndexSet(integer: 0))
    }

    func testMouseExitedClearsSelection() {
        table.selectRowIndexes(IndexSet(integer: 1), byExtendingSelection: false)
        let event = NSEvent.enterExitEvent(with: .mouseExited, location: .zero, modifierFlags: [], timestamp: 0,
                                           windowNumber: window.windowNumber, context: nil, eventNumber: 0,
                                           trackingNumber: 0, userData: nil)!
        table.mouseExited(with: event)
        XCTAssertEqual(table.selectedRowIndexes, IndexSet())
    }

    func testClassNameForInterfaceBuilder() {
        XCTAssertTrue(NSClassFromString("SuggestionTableView") == SuggestionTableView.self)
    }
}

class BRCategorySearchFieldTests: XCTestCase {
    func testClassNameForInterfaceBuilder() {
        XCTAssertTrue(NSClassFromString("BRCategorySearchField") == BRCategorySearchField.self)
        XCTAssertTrue(BRCategorySearchField.self.isSubclass(of: NSSearchField.self))
    }

    func testCategoryItems() {
        let field = BRCategorySearchField(frame: .zero)
        XCTAssertNil(field.value(forKey: "categoryItems"))
        let item = NSMenuItem(title: "a", action: nil, keyEquivalent: "")
        field.categoryItems = [item]
        XCTAssertEqual(field.categoryItems, [item])
    }
}

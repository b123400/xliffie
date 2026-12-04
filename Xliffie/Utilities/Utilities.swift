//
//  Utilities.swift
//  Xliffie
//
//  Created by b123400 on 2023/08/09.
//  Copyright © 2023 b123400. All rights reserved.
//

import AppKit

@objc enum StringFormat: UInt {
    case allUpper
    case initialUpper
    case allLower
    case unknown
}

// String operations go through NSString so results match the Objective-C version exactly
// (UTF-16 indexing, literal equality, Foundation case mapping).
@objc(Utilities)
class Utilities: NSObject {

    @objc(batch:limit:callback:)
    static func batch(_ items: [Any], limit: Int, callback: ([Any]) -> Any) -> [Any] {
        var results: [Any] = []
        var index = 0
        while index < items.count {
            let thisBatch = Array(items[index..<min(items.count, index + limit)])
            results.append(callback(thisBatch))
            index += limit
        }
        return results
    }

    @objc(detectFormatOfString:)
    static func detectFormat(of string: String) -> StringFormat {
        let string = string as NSString
        if string.length <= 2 { return .unknown }
        let whitespaces = CharacterSet.whitespacesAndNewlines as NSCharacterSet
        let lowercaseLetters = CharacterSet.lowercaseLetters as NSCharacterSet
        let uppercaseLetters = CharacterSet.uppercaseLetters as NSCharacterSet
        var isAllUpper = true
        var isAllLower = true
        var isPrevSpace = true
        var isFirstCap = true
        for i in 0..<string.length {
            let character = string.character(at: i)
            let isWhitespace = whitespaces.characterIsMember(character)
            let isLower = lowercaseLetters.characterIsMember(character)
            let isUpper = uppercaseLetters.characterIsMember(character)
            if !isLower && !isWhitespace {
                isAllLower = false
            }
            if !isUpper && !isWhitespace {
                isAllUpper = false
            }
            if isPrevSpace && !isUpper && !isWhitespace {
                isFirstCap = false
            } else if !isPrevSpace && !isLower && !isWhitespace {
                isFirstCap = false
            }
            isPrevSpace = isWhitespace
        }
        if isFirstCap { return .initialUpper }
        if isAllUpper { return .allUpper }
        if isAllLower { return .allLower }
        return .unknown
    }

    @objc(applyFormat:toString:)
    static func applyFormat(_ format: StringFormat, to string: String) -> String {
        switch format {
        case .initialUpper:
            return (string as NSString).capitalized
        case .allLower:
            return (string as NSString).lowercased
        case .allUpper:
            return (string as NSString).uppercased
        case .unknown:
            return string
        }
    }

    @objc(applyFormatOfString:toString:)
    static func applyFormat(ofString formatString: String, to targetString: String) -> String {
        return applyFormat(detectFormat(of: formatString), to: targetString)
    }

    @objc(stringForDevice:)
    static func string(forDevice deviceString: String?) -> String? {
        switch deviceString {
        case "iphone"?:
            return "􀟜 iPhone"
        case "mac"?:
            return "􀙗 Mac"
        case "appletv"?:
            return "􀡴 Apple TV"
        case "applevision"?:
            return "Apple Vision"
        case "applewatch"?:
            return "􀟤 Apple Watch"
        case "ipad"?:
            return "􀟠 iPad"
        case "ipod"?:
            return "􀢺 iPod"
        default:
            return nil
        }
    }

    @objc(refillMenu:withAllAvailableLocalesWithTarget:action:)
    static func refillMenu(_ result: NSMenu, withAllAvailableLocalesWithTarget target: Any, action: Selector) {
        result.removeAllItems()
        let targetLanguages = NSMutableArray()

        let localeIdentifiers = (NSLocale.availableLocaleIdentifiers as NSArray)
            .sortedArray(using: #selector(NSString.compare(_:))) as! [String]
        for localeIdentifier in localeIdentifiers {
            let locale = NSLocale(localeIdentifier: localeIdentifier)
            let thisLanguageCode = locale.object(forKey: .languageCode) as? String
            let thisLanguageScript = locale.object(forKey: .scriptCode) as? String

            let lastLanguageSet = targetLanguages.lastObject as? LanguageSet
            var lastLanguageCode: String?
            var lastLanguageScript: String?
            if let lastLanguageIdentifier = lastLanguageSet?.mainLanguage {
                let lastLocale = NSLocale(localeIdentifier: lastLanguageIdentifier)
                lastLanguageCode = lastLocale.object(forKey: .languageCode) as? String
                lastLanguageScript = lastLocale.object(forKey: .scriptCode) as? String
            }

            if !stringsEqual(lastLanguageCode, thisLanguageCode) ||
                (thisLanguageScript != nil && !stringsEqual(lastLanguageScript, thisLanguageScript)) {

                // make new language set
                let thisLanguageSet = LanguageSet()
                thisLanguageSet.mainLanguage = localeIdentifier
                targetLanguages.add(thisLanguageSet)

            } else {
                // this code is same as last code, means this is a sub-language of the last one
                // like: zh_Hant -> zh_Hang_HK
                lastLanguageSet?.subLanguages.add(localeIdentifier)
            }
        }
        targetLanguages.sort { obj1, obj2 in
            let displayName1 = Utilities.displayName(forLocaleIdentifier: (obj1 as! LanguageSet).mainLanguage)
            let displayName2 = Utilities.displayName(forLocaleIdentifier: (obj2 as! LanguageSet).mainLanguage)
            return (displayName1 as NSString?)?.compare(displayName2 ?? "") ?? .orderedSame
        }

        for case let languageSet as LanguageSet in targetLanguages {

            let languageName = displayName(forLocaleIdentifier: languageSet.mainLanguage) ?? ""
            let thisItem = NSMenuItem(title: languageName, action: action, keyEquivalent: "")
            thisItem.target = target as AnyObject
            thisItem.representedObject = languageSet.mainLanguage

            if languageSet.subLanguages.count > 0 {
                // one more same item in sub menu
                let subMenu = NSMenu()
                thisItem.submenu = subMenu
                let subItem = NSMenuItem(title: languageName, action: action, keyEquivalent: "")
                subItem.target = target as AnyObject
                subItem.representedObject = languageSet.mainLanguage
                subMenu.addItem(subItem)

                // all sub languages
                for case let subLanguage as String in languageSet.subLanguages {
                    let subLanguageName = displayName(forLocaleIdentifier: subLanguage) ?? ""
                    let item = NSMenuItem(title: subLanguageName, action: action, keyEquivalent: "")
                    item.target = target as AnyObject
                    item.representedObject = subLanguage
                    subMenu.addItem(item)
                }
            }

            result.addItem(thisItem)
        }

        // preferred language in systems
        if NSLocale.preferredLanguages.count > 0 {
            result.insertItem(NSMenuItem.separator(), at: 0)
            // more likely to be selected, so put to top
            for preferredLanguageIdentifier in NSLocale.preferredLanguages.reversed() {
                let preferredLanguage = displayName(forLocaleIdentifier: preferredLanguageIdentifier) ?? ""

                let menuItem = result.insertItem(withTitle: preferredLanguage,
                                                 action: action,
                                                 keyEquivalent: "",
                                                 at: 0)
                menuItem.target = target as AnyObject
                menuItem.representedObject = preferredLanguageIdentifier
            }
        }
    }

    // Same as Objective-C [a isEqualToString:b]: false when either side is nil.
    private static func stringsEqual(_ a: String?, _ b: String?) -> Bool {
        guard let a = a, let b = b else { return false }
        return (a as NSString).isEqual(to: b)
    }

    @objc(displayNameForLocaleIdentifier:)
    static func displayName(forLocaleIdentifier identifier: String?) -> String? {
        guard let identifier = identifier else { return nil }

        if let languageName = (NSLocale.current as NSLocale).displayName(forKey: .identifier, value: identifier) {
            return languageName
        }
        // It looks like there's a locale "bgc" which only has name in the en locale
        // we need a backup locale if our current locale doesn't know the name
        let backupLocale = NSLocale(localeIdentifier: "en")
        return backupLocale.displayName(forKey: .identifier, value: identifier)
    }

    /**
     * Generates a list of fallback locale code, e.g.
     * Input: zh_Hant_HK
     * Outout: [zh_Hant_HK, zh_Hant, zh]
     */
    @objc(fallbacksWithLocale:)
    static func fallbacks(withLocale localeCode: String?) -> [String] {
        guard let localeCode = localeCode else { return [] }
        let code = localeCode as NSString
        var results = [localeCode]
        for i in stride(from: code.length - 1, through: 0, by: -1) {
            let lastChar = code.substring(with: NSRange(location: i, length: 1))
            if lastChar == "-" || lastChar == "_" {
                results.append(code.substring(to: i))
            }
        }
        return results
    }
}

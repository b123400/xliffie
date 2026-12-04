//
//  NSString+Pangu.swift
//  Pangu.Objective-C
//
//  Created by Cee on 26/07/2015.
//  Copyright (c) 2015 Cee. All rights reserved.
//

import Foundation

extension NSString {

    @objc(spacing:)
    static func spacing(_ text: String) -> String {
        let CJK_STRING = "([\\p{InHiragana}\\p{InKatakana}\\p{InBopomofo}\\p{InCJKCompatibilityIdeographs}\\p{InCJKUnifiedIdeographs}])"

        func regex(_ pattern: String, _ options: NSRegularExpression.Options = []) -> NSRegularExpression {
            return try! NSRegularExpression(pattern: pattern, options: options)
        }

        let cjk_ans_regex = regex(CJK_STRING + "([a-z0-9`~@\\$%\\^&\\*\\-_\\+=\\|\\\\/])", .caseInsensitive)

        let ans_cjk_regex = regex("([a-z0-9`~!\\$%\\^&\\*\\-_\\+=\\|\\\\;:,\\./\\?])" + CJK_STRING, .caseInsensitive)

        let cjk_quote_regex = regex(CJK_STRING + "([\"'])")

        let quote_cjk_regex = regex("([\"'])" + CJK_STRING)

        let fix_quote_regex = regex("([\"'])(\\s*)(.+?)(\\s*)([\"'])")

        let cjk_bracket_cjk_regex = regex(CJK_STRING + "([\\({\\[]+(.*?)[\\)}\\]]+)" + CJK_STRING)

        let cjk_bracket_regex = regex(CJK_STRING + "([\\(\\){}\\[\\]<>])")

        let bracket_cjk_regex = regex("([\\(\\){}\\[\\]<>])" + CJK_STRING)

        let fix_bracket_regex = regex("([(\\({\\[)]+)(\\s*)(.+?)(\\s*)([\\)}\\]]+)")

        let cjk_hash_regex = regex(CJK_STRING + "(#(\\S+))")

        let hash_cjk_regex = regex("((\\S+)#)" + CJK_STRING)

        func replace(_ regex: NSRegularExpression, _ text: String, _ template: String) -> String {
            return regex.stringByReplacingMatches(in: text,
                                                  options: [],
                                                  range: NSRange(location: 0, length: (text as NSString).length),
                                                  withTemplate: template)
        }

        var text = text

        text = replace(cjk_quote_regex, text, "$1 $2")

        text = replace(quote_cjk_regex, text, "$1 $2")

        text = replace(fix_quote_regex, text, "$1$3$5")

        // CJK and brackets
        let oldText = text
        let newText = replace(cjk_bracket_cjk_regex, text, "$1 $2 $4")
        text = newText

        if (oldText as NSString).isEqual(to: newText) {
            text = replace(cjk_bracket_regex, text, "$1 $2")
            text = replace(bracket_cjk_regex, text, "$1 $2")
        }

        text = replace(fix_bracket_regex, text, "$1$3$5")

        // CJK and hash
        text = replace(cjk_hash_regex, text, "$1 $2")
        text = replace(hash_cjk_regex, text, "$1 $3")

        // CJK and ANS
        text = replace(cjk_ans_regex, text, "$1 $2")
        text = replace(ans_cjk_regex, text, "$1 $2")

        return text
    }
}

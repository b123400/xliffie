//
//  DocumentTextFinderClientEntry.swift
//  Xliffie
//
//  Created by b123400 on 2023/03/30.
//  Copyright © 2023 b123400. All rights reserved.
//

import Foundation

@objc enum DocumentTextFinderClientEntryType: UInt {
    case source
    case target
}

@objc(DocumentTextFinderClientEntry)
class DocumentTextFinderClientEntry: NSObject {

    @objc var type: DocumentTextFinderClientEntryType = .source
    @objc var pairGroup: TranslationPairGroup!
    @objc var range = NSRange(location: 0, length: 0)

    private var _pair: TranslationPair?
    // falls back to the group's main pair when no pair is set
    @objc var pair: TranslationPair! {
        get { return _pair ?? pairGroup?.mainPair }
        set { _pair = newValue }
    }

    // Implicitly unwrapped: nil when there is no pair, as in Objective-C.
    @objc func string() -> String! {
        if type == .source {
            return pair?.plainSourceForDisplayWithModifier()
        }
        return pair?.target
    }

    @objc func attributedString() -> NSAttributedString! {
        if type == .source {
            return pair?.sourceForDisplayWithFormatSpecifierReplaced()
        }
        return pair?.targetWithFormatSpecifierReplaced()
    }
}

//
//  Suggestion.swift
//  Xliffie
//
//  Created by b123400 on 2022/12/06.
//  Copyright © 2022 b123400. All rights reserved.
//

import AppKit

@objc enum SuggestionSource: UInt {
    case glossary = 0
    case file = 1
    case appleGlossary = 2
    case customGlossary = 3
}

@objc(Suggestion)
class Suggestion: NSObject {

    // nil until set, as in Objective-C
    @objc var title: String!
    @objc var source: SuggestionSource = .glossary
    @objc var sourceFile: File!
    @objc var appleGlossaryHitCount: Int = 0

    @objc func stringForDisplay() -> NSAttributedString? {
        if source == .glossary {
            return NSAttributedString(string: NSLocalizedString("From 📚Glossary", comment: ""))
        } else if source == .appleGlossary {
            return NSAttributedString(string: String(format: NSLocalizedString("From  Apple Glossary (%ld)", comment: ""), appleGlossaryHitCount))
        }
        if source == .file, let sourceFile = sourceFile {
            let path = sourceFile.original!
            let fileString = NSAttributedString.attributedString(withFileIcon: path)
            let fullString = NSMutableAttributedString(string: NSLocalizedString("From %@", comment: "Suggestion popup, %@ = filename"))
            fullString.replaceCharacters(in: (fullString.string as NSString).range(of: "%@"), with: fileString)
            return fullString
        } else if source == .customGlossary {
            return NSAttributedString(string: NSLocalizedString("From 📖Custom Glossary", comment: ""))
        }
        return nil
    }
}

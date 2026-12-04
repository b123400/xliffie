//
//  TranslationPairGroup.swift
//  Xliffie
//
//  Created by b123400 on 2023/10/25.
//  Copyright © 2023 b123400. All rights reserved.
//

import AppKit

@objc(TranslationPairGroup)
class TranslationPairGroup: NSObject {

    // Mutable Foundation array as before: removePluralLevel shares a child's array, and after
    // flattening it holds both TranslationPairGroup and TranslationPair. nil after a plain init().
    @objc var children: NSMutableArray!

    @objc var mainPair: TranslationPair?
    @objc var pathName: String?

    @objc var groupModifierKey: String?

    @objc(groupsWithTranslationPairs:)
    static func groups(withTranslationPairs pairs: [TranslationPair]) -> [Any] {
        let results = NSMutableArray()

        for pair in pairs {
            let modifiers = pair.transUnitModifiers() ?? []
            if modifiers.count == 0 {
                results.add(TranslationPairGroup(mainPair: pair))
                continue
            }
            let lastGroup = results.lastObject as? TranslationPairGroup
            if lastGroup?.tryAdd(pair) != true {
                let group = TranslationPairGroup(child: pair)
                results.add(group)
            }
        }
        for case let rootGroup as TranslationPairGroup in results {
            let newChildren = NSMutableArray()
            for case let group as TranslationPairGroup in rootGroup.children! {
                if group.pathName == "device" {
                    for case let groupChild as TranslationPairGroup in group.children! {
                        groupChild.groupModifierKey = group.pathName
                    }
                    newChildren.addObjects(from: group.children as! [Any])
                } else if group.pathName == "substitutions" {
                    for case let groupChild as TranslationPairGroup in group.children! {
                        groupChild.groupModifierKey = group.pathName
                    }
                    newChildren.addObjects(from: group.children as! [Any])
                } else {
                    newChildren.add(group)
                }
            }
            rootGroup.children = newChildren
        }
        return flattened(results) as! [Any]
    }

    private static func flattened(_ groups: NSArray) -> NSMutableArray {
        let results = NSMutableArray()
        for case let group as TranslationPairGroup in groups {
            group.removePluralLevel()
            if let mainPair = group.mainPair, group.children.count == 0 {
                results.add(mainPair)
                continue
            }
            group.children = flattened(group.children)
            results.add(group)
        }
        return results
    }

    @discardableResult
    private func removePluralLevel() -> Bool {
        if children.count == 1 && (children.firstObject as? TranslationPairGroup)?.pathName == "plural" {
            children = (children.firstObject as! TranslationPairGroup).children
            return true
        } else {
            for case let group as TranslationPairGroup in children! {
                if group.removePluralLevel() { return true }
            }
        }
        return false
    }

    private convenience init(pathName: String) {
        self.init()
        children = NSMutableArray()
        groupModifierKey = nil
        self.pathName = pathName
    }

    private convenience init(mainPair pair: TranslationPair) {
        self.init()
        children = NSMutableArray()
        groupModifierKey = nil
        mainPair = pair
    }

    private convenience init(child pair: TranslationPair) {
        self.init()
        children = NSMutableArray()
        groupModifierKey = nil
        let child = ensureChildPath(pair.transUnitModifierPath() ?? [])
        child.mainPair = pair
    }

    private func ensureChildPath(_ path: [String]) -> TranslationPairGroup {
        if path.count == 0 {
            return self
        }
        let currentName = path[0]
        let rest = Array(path[1...])
        for case let group as TranslationPairGroup in children! {
            if Self.stringsEqual(group.pathName, currentName) {
                return group.ensureChildPath(rest)
            }
        }
        let newGroup = TranslationPairGroup(pathName: currentName)
        children.add(newGroup)
        return newGroup.ensureChildPath(rest)
    }

    private func tryAdd(_ pair: TranslationPair) -> Bool {
        if !Self.stringsEqual(pair.transUnitIdWithoutModifiers(), transUnitIdWithoutModifiers()) {
            return false
        }
        let group = ensureChildPath(pair.transUnitModifierPath() ?? [])
        group.mainPair = pair
        return true
    }

    // Same as Objective-C [a isEqual:b]: false when a is nil.
    private static func stringsEqual(_ a: String?, _ b: String?) -> Bool {
        return (a as NSString?)?.isEqual(b) == true
    }

    @objc func transUnitIdWithoutModifiers() -> String? {
        if let mainPair = mainPair {
            return mainPair.transUnitIdWithoutModifiers()
        }
        guard let children = children else { return nil }
        for child in children {
            // after flattening, children can be pairs as well as groups
            let tuId: String?
            if let group = child as? TranslationPairGroup {
                tuId = group.transUnitIdWithoutModifiers()
            } else {
                tuId = (child as? TranslationPair)?.transUnitIdWithoutModifiers()
            }
            if let tuId = tuId { return tuId }
        }
        return nil
    }

    @objc func stringForSourceColumn() -> Any? {
        if groupModifierKey == "substitutions" {
            let attachment = NSTextAttachment()
            let cell = BRTextAttachmentCell(textCell: pathName ?? "")
            cell.backgroundColor = .systemPurple
            attachment.attachmentCell = cell
            return NSAttributedString(attachment: attachment)
        } else if groupModifierKey == "device" {
            if let s = Utilities.string(forDevice: pathName) {
                return s
            }
        }
        if let source = mainPair?.sourceForDisplayWithFormatSpecifierReplaced() {
            return source
        }
        return pathName ?? transUnitIdWithoutModifiers()
    }
}

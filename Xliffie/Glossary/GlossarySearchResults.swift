//
//  GlossarySearchResults.swift
//  Xliffie
//
//  Created by b123400 on 2023/08/02.
//  Copyright © 2023 b123400. All rights reserved.
//

import Foundation

@objc(GlossarySearchResults)
class GlossarySearchResults: NSObject {

    // source -> (target -> result). Foundation dictionaries, not Swift ones, so keys
    // compare and hash like NSString, as before.
    private let results = NSMutableDictionary()

    @objc(addSearchResults:)
    func addSearchResults(_ results: [GlossarySearchRow]) {
        for row in results {
            addResult(withSource: row.source, target: row.target, bundlePath: row.bundlePath)
        }
    }

    @objc(addResultWithSource:target:bundlePath:)
    func addResult(withSource source: String, target: String, bundlePath: String) {
        let target = Utilities.applyFormat(ofString: source, to: target)
        let source = (source as NSString).lowercased
        if results[source] == nil {
            results[source] = NSMutableDictionary()
        }
        let targets = results[source] as! NSMutableDictionary
        if targets[target] == nil {
            let result = GlossarySearchResult()
            result.target = target
            targets[target] = result
        }
        (targets[target] as! GlossarySearchResult).addBundlePath(bundlePath)
    }

    @objc(targetsWithSource:)
    func targets(withSource source: String) -> [GlossarySearchResult] {
        let source = ((source as NSString).lowercased as NSString).trimmingCharacters(in: .whitespacesAndNewlines)
        // Objective-C returned nil here; callers only iterate, so an empty array behaves the same.
        guard let targets = results[source] as? NSDictionary else { return [] }
        let sorted = (targets.allValues as NSArray)
            .sortedArray(using: [NSSortDescriptor(key: "bundlePathCount", ascending: false)])
        return sorted as! [GlossarySearchResult]
    }

    override var description: String {
        return "GlossarySearchResults \(results)"
    }
}

//
//  GlossarySearchResult.swift
//  Xliffie
//
//  Created by b123400 on 2023/08/02.
//  Copyright © 2023 b123400. All rights reserved.
//

import Foundation

@objc(GlossarySearchResult)
class GlossarySearchResult: NSObject {

    @objc var target: String!
    @objc var bundlePathSet = NSMutableOrderedSet()

    @objc(addBundlePath:)
    func addBundlePath(_ bundlePath: String) {
        bundlePathSet.add(bundlePath)
    }

    @objc func bundlePaths() -> [String] {
        return bundlePathSet.array as! [String]
    }

    // A method, not a property, as before; GlossarySearchResults sorts on it through KVC.
    @objc func bundlePathCount() -> NSNumber {
        return NSNumber(value: UInt(bundlePaths().count))
    }

    override var description: String {
        return "GlossarySearchResult, target = \(target ?? "(null)"), bundlePath = \(bundlePaths() as NSArray)"
    }
}

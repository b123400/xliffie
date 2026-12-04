//
//  GlossaryReverseSearchResult.swift
//  Xliffie
//
//  Created by b123400 on 2023/08/01.
//  Copyright © 2023 b123400. All rights reserved.
//

import Foundation

@objc(GlossaryReverseSearchResult)
class GlossaryReverseSearchResult: NSObject, NSCopying {

    // nil until set, as in Objective-C
    @objc var source: String!
    @objc var bundlePath: String!

    // Compares and hashes like NSString, and a nil property never equals anything,
    // matching [self.source isEqual:r.source] in Objective-C.
    override func isEqual(_ object: Any?) -> Bool {
        guard let r = object as? GlossaryReverseSearchResult else { return false }
        return (source as NSString?)?.isEqual(r.source) == true
            && (bundlePath as NSString?)?.isEqual(r.bundlePath) == true
    }

    override var hash: Int {
        return ((source as NSString?)?.hash ?? 0) ^ ((bundlePath as NSString?)?.hash ?? 0)
    }

    func copy(with zone: NSZone? = nil) -> Any {
        let r = GlossaryReverseSearchResult()
        r.source = source
        r.bundlePath = bundlePath
        return r
    }

    override var description: String {
        return "GlossaryReverseSearchResult, source = \(source ?? "(null)"), bundlePath = \(bundlePath ?? "(null)")"
    }
}

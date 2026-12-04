//
//  LanguageSet.swift
//  Xliffie
//
//  Created by b123400 on 2024/02/08.
//  Copyright © 2024 b123400. All rights reserved.
//

import Foundation

@objc(LanguageSet)
class LanguageSet: NSObject {
    // language code, not name
    @objc var mainLanguage: String!
    @objc var subLanguages = NSMutableArray()
}

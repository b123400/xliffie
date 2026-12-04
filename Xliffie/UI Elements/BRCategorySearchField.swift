//
//  BRCategorySearchField.swift
//  Xliffie
//
//  Created by b123400 on 2023/04/04.
//  Copyright © 2023 b123400. All rights reserved.
//

import Cocoa

@objc(BRCategorySearchField)
class BRCategorySearchField: NSSearchField {

    @objc var categoryItems: [NSMenuItem]!

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        // Drawing code here.
    }
}

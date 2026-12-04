//
//  GlossaryFileRow.swift
//  Xliffie
//
//  Created by b123400 on 2021/09/28.
//  Copyright © 2021 b123400. All rights reserved.
//

import Foundation

@objc(GlossaryFileRow)
class GlossaryFileRow: NSObject {
    // nil until set, as in Objective-C
    @objc var file: File!
    @objc var rows: [GlossaryRow]!
}

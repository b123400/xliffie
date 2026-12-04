//
//  NSImage+SystemImage.swift
//  Xliffie
//
//  Created by b123400 on 2023/04/06.
//  Copyright © 2023 b123400. All rights reserved.
//

import AppKit

extension NSImage {

    @objc(systemImageWithFallbackNamed:)
    static func systemImage(withFallbackNamed name: String) -> NSImage? {
        return NSImage(systemSymbolName: name, accessibilityDescription: nil) ?? NSImage(named: name)
    }

    @objc(tintedImageWithColor:)
    func tintedImage(with color: NSColor) -> NSImage {
        return NSImage(size: size, flipped: false) { dstRect in
            self.draw(in: dstRect, from: .zero, operation: .sourceOver, fraction: 1.0)
            color.set()
            dstRect.fill(using: .sourceAtop)
            return true
        }
    }
}

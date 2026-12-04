//
//  RoundedCornersView.swift
//  Xliffie
//
//  Created by b123400 on 2022/12/06.
//  Copyright © 2022 b123400. All rights reserved.
//

import Cocoa

@objc(RoundedCornersView)
class RoundedCornersView: NSView {

    private var _radius: CGFloat = 0
    private var _backgroundColor: NSColor?

    @objc var radius: CGFloat {
        get { _radius != 0 ? _radius : 16 }
        set { _radius = newValue }
    }

    @objc var backgroundColor: NSColor? {
        get { _backgroundColor ?? NSColor.windowBackgroundColor }
        set { _backgroundColor = newValue }
    }

    override func draw(_ dirtyRect: NSRect) {
        let borderPath = NSBezierPath(roundedRect: bounds, xRadius: radius, yRadius: radius)
        backgroundColor?.setFill()
        borderPath.fill()
    }
}

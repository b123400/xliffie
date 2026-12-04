//
//  SuggestionTableView.swift
//  Xliffie
//
//  Created by b123400 on 2023/08/08.
//  Copyright © 2023 b123400. All rights reserved.
//

import Cocoa

@objc(SuggestionTableView)
class SuggestionTableView: NSTableView {

    private var trackingTag: NSView.TrackingRectTag = 0

    override func awakeFromNib() {
        window?.acceptsMouseMovedEvents = true
        trackingTag = addTrackingRect(frame, owner: self, userData: nil, assumeInside: false)
    }

    deinit {
        removeTrackingRect(trackingTag)
    }

    override func mouseMoved(with theEvent: NSEvent) {
        let point = convert(theEvent.locationInWindow, from: nil)
        let row = self.row(at: point)
        // A nil delegate answers NO in Objective-C.
        if delegate?.tableView?(self, shouldSelectRow: row) != true { return }
        if row == -1 {
            selectRowIndexes(IndexSet(), byExtendingSelection: false)
            return
        }
        if row != selectedRow {
            selectRowIndexes(IndexSet(integer: row), byExtendingSelection: false)
        }
    }

    override func mouseExited(with event: NSEvent) {
        selectRowIndexes(IndexSet(), byExtendingSelection: false)
    }
}

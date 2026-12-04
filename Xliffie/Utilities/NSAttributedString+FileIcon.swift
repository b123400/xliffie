//
//  NSAttributedString+FileIcon.swift
//  Xliffie
//
//  Created by b123400 on 2022/12/06.
//  Copyright © 2022 b123400. All rights reserved.
//

import AppKit
import CoreServices

extension NSAttributedString {

    @objc(attributedStringWithFileIcon:)
    static func attributedString(withFileIcon path: String) -> NSAttributedString {
        // Same (deprecated) UTI lookup as the Objective-C version, so the icons are identical.
        let fileExtension = (path as NSString).pathExtension as CFString
        let fileUTI = UTTypeCreatePreferredIdentifierForTag(kUTTagClassFilenameExtension, fileExtension, nil)?.takeRetainedValue()
        let image = NSWorkspace.shared.icon(forFileType: (fileUTI as String?) ?? "")

        let fileString = NSMutableAttributedString()
        let attachment = NSTextAttachment()
        attachment.image = image
        attachment.bounds = CGRect(x: 0, y: -3, width: 16, height: 16)
        fileString.append(NSAttributedString(attachment: attachment))
        fileString.append(NSAttributedString(string: " "))
        fileString.append(NSAttributedString(string: path))

        return fileString
    }
}

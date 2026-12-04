//
//  NSImage+SystemImage.h
//  Xliffie
//
//  Created by b123400 on 2023/04/06.
//  Copyright © 2023 b123400. All rights reserved.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSImage (SystemImage)

+ (nullable NSImage *)systemImageWithFallbackNamed:(NSString *)name NS_SWIFT_NAME(systemImage(withFallbackNamed:));
- (NSImage *)tintedImageWithColor:(NSColor *)color NS_SWIFT_NAME(tintedImage(with:));

@end

NS_ASSUME_NONNULL_END

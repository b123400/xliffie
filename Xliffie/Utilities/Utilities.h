//
//  Utilities.h
//  Xliffie
//
//  Created by b123400 on 2023/08/09.
//  Copyright © 2023 b123400. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSUInteger, StringFormat) {
    StringFormatAllUpper,
    StringFormatInitialUpper,
    StringFormatAllLower,
    StringFormatUnknown,
};

@interface Utilities : NSObject

+ (NSArray *)batch:(NSArray *)items limit:(NSInteger)limit callback:(id (^)(NSArray *items))callback NS_SWIFT_NAME(batch(_:limit:callback:));

+ (StringFormat)detectFormatOfString:(NSString *)string NS_SWIFT_NAME(detectFormat(of:));
+ (NSString *)applyFormat:(StringFormat)format toString:(NSString *)string NS_SWIFT_NAME(applyFormat(_:to:));
+ (NSString *)applyFormatOfString:(NSString *)formatString toString:(NSString *)targetString NS_SWIFT_NAME(applyFormat(ofString:to:));

+ (nullable NSString *)stringForDevice:(NSString *)deviceString NS_SWIFT_NAME(string(forDevice:));

+ (void)refillMenu:(NSMenu *)result withAllAvailableLocalesWithTarget:(id)target action:(SEL)action NS_SWIFT_NAME(refillMenu(_:withAllAvailableLocalesWithTarget:action:));

+ (nullable NSString *)displayNameForLocaleIdentifier:(nullable NSString *)identifier NS_SWIFT_NAME(displayName(forLocaleIdentifier:));

+ (NSArray<NSString*> *)fallbacksWithLocale:(NSString * _Nullable )localeCode NS_SWIFT_NAME(fallbacks(withLocale:));

@end

NS_ASSUME_NONNULL_END

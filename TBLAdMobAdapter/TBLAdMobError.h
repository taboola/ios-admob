//
//  TBLAdMobError.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>

#import "TBLAdMobErrorConstants.h"

NS_ASSUME_NONNULL_BEGIN

/// Builds the `NSError`s this adapter hands to AdMob.
@interface TBLAdMobError : NSObject

+ (NSError *)adapterErrorWithCode:(TBLAdMobErrorCode)code message:(NSString *)message;

/// A failure the Taboola SDK reported; @c message is the SDK's text.
+ (NSError *)taboolaSdkErrorWithMessage:(nullable NSString *)message;

+ (NSError *)unexpectedErrorWithException:(NSException *)exception;

@end

NS_ASSUME_NONNULL_END

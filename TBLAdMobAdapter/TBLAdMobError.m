//
//  TBLAdMobError.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "TBLAdMobError.h"
#import "TBLAdMobConstants.h"

#if __has_include(<TaboolaSDK/TaboolaSDK.h>)
#import <TaboolaSDK/TaboolaSDK.h>
#else
#import "TaboolaSDK.h"
#endif

NS_ASSUME_NONNULL_BEGIN

static NSString *const kTBLAdMobUnknownErrorMessage = @"unknown";

@implementation TBLAdMobError

+ (NSError *)adapterErrorWithCode:(TBLAdMobErrorCode)code message:(NSString *)message {
    return [self errorWithDomain:kTBLAdMobErrorDomain code:code message:message];
}

+ (NSError *)taboolaSdkErrorWithMessage:(nullable NSString *)message {
    return [self errorWithDomain:kTBLAdMobTaboolaSdkErrorDomain
                            code:kTBLAdMobTaboolaSdkErrorCode
                         message:message.length ? message : kTBLAdMobUnknownErrorMessage];
}

+ (NSError *)unexpectedErrorWithException:(NSException *)exception {
    NSString *message = [NSString
        stringWithFormat:@"Unexpected error: %@", exception.reason ?: kTBLAdMobUnknownErrorMessage];
    return [self adapterErrorWithCode:TBLAdMobErrorUnexpected message:message];
}

+ (NSError *)errorWithDomain:(NSString *)domain code:(NSInteger)code message:(NSString *)message {
    DLog(LogLevelError, @"%@ %@ (%@ %@)", kTBLAdMobLogPrefix, message, domain, @(code));
    return [NSError errorWithDomain:domain
                               code:code
                           userInfo:@{NSLocalizedDescriptionKey : message}];
}

@end

NS_ASSUME_NONNULL_END

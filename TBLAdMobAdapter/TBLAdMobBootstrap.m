//
//  TBLAdMobBootstrap.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "TBLAdMobBootstrap.h"
#import "TBLAdMobConstants.h"

#if __has_include(<TaboolaSDK/TaboolaSDK.h>)
#import <TaboolaSDK/TaboolaSDK.h>
#else
#import "TaboolaSDK.h"
#endif

NS_ASSUME_NONNULL_BEGIN

@implementation TBLAdMobBootstrap

+ (BOOL)ensureReady:(NSString *)publisherId {
    if (!NSClassFromString(@"Taboola")) {
        return NO;
    }

    dispatch_async(dispatch_get_main_queue(), ^{
        TBLPublisherInfo *registered = [Taboola getPublisherInfo];
        if (registered) {
            if ([registered.publisherName isEqualToString:publisherId]) {
                DLog(LogLevelDebug, @"%@ Publisher '%@' already registered", kTBLAdMobLogPrefix, publisherId);
            } else {
                DLog(LogLevelWarning,
                     @"%@ Custom Event publisher '%@' differs from the registered publisher "
                     @"'%@'; keeping the registered one", kTBLAdMobLogPrefix,
                     publisherId, registered.publisherName);
            }
            return;
        }
        DLog(LogLevelDebug, @"%@ Registering publisher '%@' from the Custom Event parameter", kTBLAdMobLogPrefix,
             publisherId);
        TBLPublisherInfo *info = [[TBLPublisherInfo alloc] initWithPublisherName:publisherId];
        [Taboola initWithPublisherInfo:info];
    });
    return YES;
}

@end

NS_ASSUME_NONNULL_END

//
//  TBLAdMobBootstrap.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Registers the publisher with the Taboola SDK. The iOS adapter links the SDK directly, so unlike
/// Android there is no plugin to load at runtime.
@interface TBLAdMobBootstrap : NSObject

/// Registers @c publisherId unless the app already registered a publisher, which always wins.
/// Posted to the main queue; loads post after it, so a load always sees a registered publisher.
/// @return NO when the Taboola SDK is not in the app.
+ (BOOL)ensureReady:(NSString *)publisherId;

@end

NS_ASSUME_NONNULL_END

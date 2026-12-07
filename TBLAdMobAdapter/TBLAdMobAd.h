//
//  TBLAdMobAd.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol TBLAdMobAd;

/// Invoked once a load result has been handed to AdMob, so the adapter can stop retaining the ad.
typedef void (^TBLAdMobLoadSettledHandler)(id<TBLAdMobAd> ad);

/// Shared contract of the per-format ad objects, used by `GADMediationAdapterTaboola` to hold each
/// ad for exactly as long as its load is in flight.
@protocol TBLAdMobAd <NSObject>

/// Set by the adapter before the load starts.
@property (nonatomic, copy, nullable) TBLAdMobLoadSettledHandler loadSettledHandler;

/// Starts the Taboola load. Safe to call from any thread.
- (void)load;

@end

NS_ASSUME_NONNULL_END

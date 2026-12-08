//
//  TBLAdMobInterstitialAd.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

#import "TBLAdMobAd.h"

NS_ASSUME_NONNULL_BEGIN

/// One AdMob interstitial request: loads and shows a Taboola interstitial, mapping its events.
@interface TBLAdMobInterstitialAd : NSObject <GADMediationInterstitialAd, TBLAdMobAd>

- (instancetype)initWithAdConfiguration:(GADMediationInterstitialAdConfiguration *)adConfiguration
                      completionHandler:
                          (GADMediationInterstitialLoadCompletionHandler)completionHandler
    NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

/// Called by `TBLAdMobInterstitialSlot` when a newer interstitial loads and takes the slot.
- (void)didGetReplaced;

@end

NS_ASSUME_NONNULL_END

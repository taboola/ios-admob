//
//  TBLAdMobInterstitialSlot.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>

@class TBLAdMobInterstitialAd;

NS_ASSUME_NONNULL_BEGIN

/// One Taboola interstitial at a time, as in the Android adapter. Main thread only.
///
/// An ad takes the slot when it loads, so a load that gets no fill leaves the earlier ad ready.
/// The SDK holds its delegates weakly, so the slot keeps any ad on screen alive until it's
/// dismissed; the current ad is referenced weakly, AdMob owns it once it loaded.
@interface TBLAdMobInterstitialSlot : NSObject

/// Makes the loaded @c ad the one interstitial; the previous one is told it was replaced.
+ (void)replaceWithAd:(TBLAdMobInterstitialAd *)ad;

+ (BOOL)isCurrentAd:(TBLAdMobInterstitialAd *)ad;

/// Keeps @c ad alive while it's on screen, even after a newer load replaced it.
+ (void)retainAdOnScreen:(TBLAdMobInterstitialAd *)ad;

/// Drops every reference to @c ad.
+ (void)releaseAd:(TBLAdMobInterstitialAd *)ad;

@end

NS_ASSUME_NONNULL_END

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
/// The SDK holds its delegates weakly, so the slot also keeps alive the current ad and any ad on
/// screen, until it's replaced or dismissed.
@interface TBLAdMobInterstitialSlot : NSObject

/// Makes @c ad the one interstitial; the previous one is told it was replaced.
+ (void)replaceWithAd:(TBLAdMobInterstitialAd *)ad;

+ (BOOL)isCurrentAd:(TBLAdMobInterstitialAd *)ad;

/// Keeps @c ad alive while it's on screen, even after a newer load replaced it.
+ (void)retainAdOnScreen:(TBLAdMobInterstitialAd *)ad;

/// Drops every reference to @c ad.
+ (void)releaseAd:(TBLAdMobInterstitialAd *)ad;

@end

NS_ASSUME_NONNULL_END

//
//  TBLAdMobInterstitialSlot.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "TBLAdMobInterstitialSlot.h"

#import "TBLAdMobInterstitialAd.h"

NS_ASSUME_NONNULL_BEGIN

// Weak: every phase of an ad already has an owner (the adapter's in-flight set while it loads,
// AdMob once it loaded, adsOnScreen while it's shown), so an ad the app drops is freed at once.
static __weak TBLAdMobInterstitialAd *_Nullable currentAd;

@implementation TBLAdMobInterstitialSlot

+ (NSMutableSet<TBLAdMobInterstitialAd *> *)adsOnScreen {
    static NSMutableSet<TBLAdMobInterstitialAd *> *adsOnScreen;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        adsOnScreen = [NSMutableSet set];
    });
    return adsOnScreen;
}

+ (void)replaceWithAd:(TBLAdMobInterstitialAd *)ad {
    TBLAdMobInterstitialAd *previous = currentAd;
    currentAd = ad;
    if (previous && ![previous isEqual:ad]) {
        [previous didGetReplaced];
    }
}

+ (BOOL)isCurrentAd:(TBLAdMobInterstitialAd *)ad {
    return [currentAd isEqual:ad];
}

+ (void)retainAdOnScreen:(TBLAdMobInterstitialAd *)ad {
    [[self adsOnScreen] addObject:ad];
}

+ (void)releaseAd:(TBLAdMobInterstitialAd *)ad {
    if ([currentAd isEqual:ad]) {
        currentAd = nil;
    }
    [[self adsOnScreen] removeObject:ad];
}

@end

NS_ASSUME_NONNULL_END

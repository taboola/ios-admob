//
//  TBLAdMobBannerAd.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

#import "TBLAdMobAd.h"

NS_ASSUME_NONNULL_BEGIN

/// One AdMob banner request: loads a Taboola banner and maps its events to AdMob's callbacks.
@interface TBLAdMobBannerAd : NSObject <GADMediationBannerAd, TBLAdMobAd>

- (instancetype)initWithAdConfiguration:(GADMediationBannerAdConfiguration *)adConfiguration
                      completionHandler:(GADMediationBannerLoadCompletionHandler)completionHandler
    NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END

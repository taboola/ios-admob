//
//  TBLAdMobErrorConstants.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "TBLAdMobErrorConstants.h"

NS_ASSUME_NONNULL_BEGIN

NSString *const kTBLAdMobErrorDomain = @"com.taboola.taboola_admob";
NSString *const kTBLAdMobTaboolaSdkErrorDomain = @"com.taboola.android";

const NSInteger kTBLAdMobTaboolaSdkErrorCode = 0;

NSString *const kTBLAdMobMessageInvalidParams = @"Missing required parameters";
NSString *const kTBLAdMobMessageSdkUnavailable = @"Taboola SDK not available";
NSString *const kTBLAdMobMessageMissingPublisherId =
    @"Missing publisher_id in the Taboola Custom Event parameter";
NSString *const kTBLAdMobMessageNoAdReady = @"No ad ready to show";
NSString *const kTBLAdMobMessageInterstitialReplaced =
    @"Replaced by a newer Taboola interstitial request";
NSString *const kTBLAdMobMessageNoInterstitialToShow = @"No Taboola interstitial loaded for this ad";
NSString *const kTBLAdMobMessageUnsupportedSize = @"Unsupported banner size: Taboola serves 320x50 only";

NS_ASSUME_NONNULL_END

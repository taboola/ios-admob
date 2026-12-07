//
//  TBLAdMobErrorConstants.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

// Errors reported to AdMob, following Google's mediation adapters (same as the Android adapter):
// failures the adapter detects itself use kTBLAdMobErrorDomain; failures the Taboola SDK reports
// use kTBLAdMobTaboolaSdkErrorDomain with the SDK's message. The SDK reports errors as messages
// only, so those share kTBLAdMobTaboolaSdkErrorCode.

extern NSString *const kTBLAdMobErrorDomain;
extern NSString *const kTBLAdMobTaboolaSdkErrorDomain;

typedef NS_ENUM(NSInteger, TBLAdMobErrorCode) {
    TBLAdMobErrorInvalidParams = 101,
    TBLAdMobErrorSdkUnavailable = 102,
    TBLAdMobErrorUnexpected = 103,
    TBLAdMobErrorAdNotReady = 104,
    TBLAdMobErrorUnsupportedSize = 105
};

extern const NSInteger kTBLAdMobTaboolaSdkErrorCode;

extern NSString *const kTBLAdMobMessageInvalidParams;
extern NSString *const kTBLAdMobMessageSdkUnavailable;
extern NSString *const kTBLAdMobMessageMissingPublisherId;
extern NSString *const kTBLAdMobMessageNoAdReady;
extern NSString *const kTBLAdMobMessageInterstitialReplaced;
extern NSString *const kTBLAdMobMessageNoInterstitialToShow;
extern NSString *const kTBLAdMobMessageUnsupportedSize;

NS_ASSUME_NONNULL_END

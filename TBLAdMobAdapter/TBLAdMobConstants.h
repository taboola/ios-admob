//
//  TBLAdMobConstants.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Adapter version reported to AdMob. Keep in sync with `TaboolaSDK-AdMob.podspec`.
extern NSString *const kTBLAdMobAdapterVersion;

/// Prefix of the adapter's log messages.
extern NSString *const kTBLAdMobLogPrefix;

/// Banner extra property naming the mediation SDK ("mediatedVia", the Android SDK's key). With it, the
/// Taboola banner never runs its own auto-refresh and reports the kill switch as a load failure.
extern NSString *const kTBLAdMobMediatedViaKey;
/// Value of kTBLAdMobMediatedViaKey for banners served through AdMob.
extern NSString *const kTBLAdMobMediatedViaValue;

/// Key under which AdMob delivers the Custom Event "Parameter" field from the dashboard.
extern NSString *const kTBLAdMobCredentialParameterKey;

#pragma mark - Keys of the Taboola JSON the publisher enters in that field

extern NSString *const kTBLAdMobKeyPublisherId;
extern NSString *const kTBLAdMobKeyPlacementName;
extern NSString *const kTBLAdMobKeyPageUrl;
extern NSString *const kTBLAdMobKeyPageType;
extern NSString *const kTBLAdMobKeyMode;
extern NSString *const kTBLAdMobKeyCustomSegment;

#pragma mark - Ad events, named in the warning logged when one arrives before the ad loaded

extern NSString *const kTBLAdMobEventImpression;
extern NSString *const kTBLAdMobEventClick;
extern NSString *const kTBLAdMobEventWillPresent;
extern NSString *const kTBLAdMobEventWillDismiss;
extern NSString *const kTBLAdMobEventDismiss;
extern NSString *const kTBLAdMobEventPresentFailure;

NS_ASSUME_NONNULL_END

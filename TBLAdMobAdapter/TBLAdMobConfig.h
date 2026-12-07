//
//  TBLAdMobConfig.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

NS_ASSUME_NONNULL_BEGIN

/// The Taboola configuration AdMob delivers as a JSON blob under
/// `credentials.settings[@"parameter"]` — the Custom Event "Parameter" field of the dashboard.
///
/// Keys and requiredness are identical to the Android adapter, so a publisher can paste the same
/// blob into both dashboards.
@interface TBLAdMobConfig : NSObject

/// Taboola publisher ID. Also used to register the publisher at setup.
@property (nonatomic, copy, readonly) NSString *publisherId;
/// Taboola placement name.
@property (nonatomic, copy, readonly) NSString *placementName;
/// Page URL providing content context.
@property (nonatomic, copy, readonly) NSString *pageUrl;
/// Taboola page type for the placement, e.g. "article".
@property (nonatomic, copy, readonly) NSString *pageType;
/// Taboola rendering mode configured for the placement.
@property (nonatomic, copy, readonly) NSString *mode;
/// Optional, interstitial only; nil when the dashboard doesn't set it.
@property (nonatomic, copy, readonly, nullable) NSString *customSegment;

/// NO when any required field is missing — callers short-circuit on that and report 101.
@property (nonatomic, assign, readonly) BOOL isValid;

/// Reads the Taboola configuration from an AdMob request's credentials.
///
/// Never returns nil: an unparseable blob yields empty fields and a NO from @c isValid, so callers
/// report one well-defined error instead of branching on nil.
+ (instancetype)configFromCredentials:(GADMediationCredentials *)credentials;

@end

NS_ASSUME_NONNULL_END

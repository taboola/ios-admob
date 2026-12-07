//
//  GADMediationAdapterTaboola.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <GoogleMobileAds/GoogleMobileAds.h>

NS_ASSUME_NONNULL_BEGIN

/// The one class AdMob instantiates by name — the Custom Event "Class Name" for every Taboola ad
/// unit, whatever its format. AdMob calls the load method matching the ad unit's format; each one
/// hands the request to a per-format ad object.
///
/// The class name is configured in publishers' AdMob dashboards, so it must not change.
@interface GADMediationAdapterTaboola : NSObject <GADMediationAdapter>
@end

NS_ASSUME_NONNULL_END

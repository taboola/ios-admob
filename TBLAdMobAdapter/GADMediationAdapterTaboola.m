//
//  GADMediationAdapterTaboola.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "GADMediationAdapterTaboola.h"

#import "TBLAdMobAd.h"
#import "TBLAdMobBannerAd.h"
#import "TBLAdMobBootstrap.h"
#import "TBLAdMobConfig.h"
#import "TBLAdMobConstants.h"
#import "TBLAdMobError.h"
#import "TBLAdMobInterstitialAd.h"

#if __has_include(<TaboolaSDK/TaboolaSDK.h>)
#import <TaboolaSDK/TaboolaSDK.h>
#else
#import "TaboolaSDK.h"
#endif

NS_ASSUME_NONNULL_BEGIN

@implementation GADMediationAdapterTaboola

/// Ads whose load is still in flight. AdMob retains only the object passed to the completion
/// handler, so each ad is held here until its result settles. Adapter-wide rather than per
/// instance, so a load still reports its result if AdMob releases the adapter first. Main thread
/// only: AdMob calls the load methods on the main thread, and every load result is reported there.
+ (NSMutableSet<id<TBLAdMobAd>> *)inFlightAds {
    static NSMutableSet<id<TBLAdMobAd>> *inFlightAds;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inFlightAds = [NSMutableSet set];
    });
    return inFlightAds;
}

#pragma mark - Versions

+ (GADVersionNumber)adapterVersion {
    return [self versionNumberFromString:kTBLAdMobAdapterVersion label:@"adapter"];
}

/// 0.0.0 when the Taboola SDK is not in the app.
+ (GADVersionNumber)adSDKVersion {
    NSString *version = NSClassFromString(@"Taboola") ? [Taboola version] : @"";
    return [self versionNumberFromString:version ?: @"" label:@"SDK"];
}

+ (nullable Class<GADAdNetworkExtras>)networkExtrasClass {
    // The Taboola configuration comes from the dashboard Parameter only
    return nil;
}

#pragma mark - Setup

/// Registers the publisher from the dashboard JSON, so the first load only fetches the ad.
+ (void)setUpWithConfiguration:(GADMediationServerConfiguration *)configuration
             completionHandler:(GADMediationAdapterSetUpCompletionBlock)completionHandler {
    NSString *publisherId = nil;
    for (GADMediationCredentials *credentials in configuration.credentials) {
        NSString *candidate = [TBLAdMobConfig configFromCredentials:credentials].publisherId;
        if (candidate.length) {
            publisherId = candidate;
            break;
        }
    }

    if (!publisherId) {
        completionHandler([TBLAdMobError adapterErrorWithCode:TBLAdMobErrorInvalidParams
                                                      message:kTBLAdMobMessageMissingPublisherId]);
        return;
    }

    if (![TBLAdMobBootstrap ensureReady:publisherId]) {
        completionHandler([TBLAdMobError adapterErrorWithCode:TBLAdMobErrorSdkUnavailable
                                                      message:kTBLAdMobMessageSdkUnavailable]);
        return;
    }

    // setup succeeded
    completionHandler(nil);
}

#pragma mark - Loading

- (void)loadBannerForAdConfiguration:(GADMediationBannerAdConfiguration *)adConfiguration
                   completionHandler:(GADMediationBannerLoadCompletionHandler)completionHandler {
    TBLAdMobBannerAd *ad = [[TBLAdMobBannerAd alloc] initWithAdConfiguration:adConfiguration
                                                           completionHandler:completionHandler];
    [self startLoadingAd:ad];
}

- (void)loadInterstitialForAdConfiguration:
            (GADMediationInterstitialAdConfiguration *)adConfiguration
                         completionHandler:
                             (GADMediationInterstitialLoadCompletionHandler)completionHandler {
    TBLAdMobInterstitialAd *ad = [[TBLAdMobInterstitialAd alloc] initWithAdConfiguration:adConfiguration
                                                                       completionHandler:completionHandler];
    [self startLoadingAd:ad];
}

/// Retains the ad for as long as its load is in flight, then starts it.
- (void)startLoadingAd:(id<TBLAdMobAd>)ad {
    [[GADMediationAdapterTaboola inFlightAds] addObject:ad];
    ad.loadSettledHandler = ^(id<TBLAdMobAd> settledAd) {
        // Posted: a failed load is reported from inside a Taboola SDK callback, and releasing the
        // ad there would free its page and unit while the SDK is still running on them
        dispatch_async(dispatch_get_main_queue(), ^{
            [[GADMediationAdapterTaboola inFlightAds] removeObject:settledAd];
        });
    };
    [ad load];
}

#pragma mark - Helpers

/// "major.minor.patch[-suffix]" to GADVersionNumber; anything else is logged and reported as 0.0.0.
+ (GADVersionNumber)versionNumberFromString:(NSString *)version label:(NSString *)label {
    GADVersionNumber versionNumber = {0, 0, 0};
    NSString *trimmed = [version componentsSeparatedByString:@"-"].firstObject ?: @"";
    NSArray<NSString *> *components = [trimmed componentsSeparatedByString:@"."];
    if (components.count >= 3) {
        versionNumber.majorVersion = components[0].integerValue;
        versionNumber.minorVersion = components[1].integerValue;
        versionNumber.patchVersion = components[2].integerValue;
        return versionNumber;
    }
    DLog(LogLevelError, @"%@ Unexpected %@ version format: '%@'. Reporting 0.0.0 for %@.", kTBLAdMobLogPrefix,
         label, version, label);
    return versionNumber;
}

@end

NS_ASSUME_NONNULL_END

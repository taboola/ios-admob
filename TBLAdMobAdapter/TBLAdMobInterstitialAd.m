//
//  TBLAdMobInterstitialAd.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "TBLAdMobInterstitialAd.h"

#import "TBLAdMobBootstrap.h"
#import "TBLAdMobConfig.h"
#import "TBLAdMobConstants.h"
#import "TBLAdMobError.h"
#import "TBLAdMobInterstitialSlot.h"

#if __has_include(<TaboolaSDK/TaboolaSDK.h>)
#import <TaboolaSDK/TaboolaSDK.h>
#else
#import "TaboolaSDK.h"
#endif

NS_ASSUME_NONNULL_BEGIN

@interface TBLAdMobInterstitialAd () <TBLClassicInterstitialDelegate>

@property (nonatomic, strong, readonly) GADMediationInterstitialAdConfiguration *adConfiguration;
@property (nonatomic, copy, nullable) GADMediationInterstitialLoadCompletionHandler loadCompletion;
/// Set when the load succeeds; show, impression, click and dismiss are reported through it.
/// Weak, as in Google's own adapters: AdMob owns it, and it may hold the ad.
@property (nonatomic, weak, nullable) id<GADMediationInterstitialAdEventDelegate> eventDelegate;
@property (nonatomic, strong, nullable) TBLClassicPage *page;

// AdMob and the Taboola SDK both call in on the main thread
@property (nonatomic, assign) BOOL didReportLoadResult;
@property (nonatomic, assign) BOOL isAdReady;
// The SDK reports "not loaded" for a show on its load-failure callback; this routes it
@property (nonatomic, assign) BOOL showRequested;
@property (nonatomic, assign) BOOL presented;

@end

@implementation TBLAdMobInterstitialAd

@synthesize loadSettledHandler = _loadSettledHandler;

- (instancetype)initWithAdConfiguration:(GADMediationInterstitialAdConfiguration *)adConfiguration
                      completionHandler:
                          (GADMediationInterstitialLoadCompletionHandler)completionHandler {
    self = [super init];
    if (self) {
        _adConfiguration = adConfiguration;
        _loadCompletion = [completionHandler copy];
    }
    return self;
}

#pragma mark - TBLAdMobAd

- (void)load {
    TBLAdMobConfig *config = [TBLAdMobConfig configFromCredentials:self.adConfiguration.credentials];
    if (!config.isValid) {
        [self failLoadWithError:[TBLAdMobError adapterErrorWithCode:TBLAdMobErrorInvalidParams
                                                            message:kTBLAdMobMessageInvalidParams]];
        return;
    }

    // A load can arrive before setup finishes
    if (![TBLAdMobBootstrap ensureReady:config.publisherId]) {
        [self failLoadWithError:[TBLAdMobError adapterErrorWithCode:TBLAdMobErrorSdkUnavailable
                                                            message:kTBLAdMobMessageSdkUnavailable]];
        return;
    }

    // Queued behind the publisher registration posted by -ensureReady:
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf startLoadWithConfig:config];
    });
}

- (void)startLoadWithConfig:(TBLAdMobConfig *)config {
    @try {
        self.page = [[TBLClassicPage alloc] initWithPageType:config.pageType
                                                     pageUrl:config.pageUrl
                                                    delegate:self
                                                  scrollView:nil];
        [self.page initInterstitialWithPlacement:config.placementName
                                            mode:config.mode
                                        delegate:self
                                   customSegment:config.customSegment];
        [self.page loadInterstitial];
    } @catch (NSException *exception) {
        [self failLoadWithError:[TBLAdMobError unexpectedErrorWithException:exception]];
        [self releasePage];
    }
}

/// Only a loaded ad holds the slot, so the replaced one has already reported its load.
- (void)didGetReplaced {
    // One on screen stays until it's dismissed
    if (self.isOnScreen) {
        return;
    }
    // AdMob has no event for an invalidated ad; a later present fails as not ready
    self.isAdReady = NO;
    [self releasePage];
}

- (BOOL)isOnScreen {
    return self.showRequested || self.presented;
}

#pragma mark - GADMediationInterstitialAd

/// The SDK presents on the top-most view controller itself and ignores @c viewController.
- (void)presentFromViewController:(UIViewController *)viewController {
    if (!self.isAdReady) {
        [self failShowWithError:[TBLAdMobError adapterErrorWithCode:TBLAdMobErrorAdNotReady
                                                            message:kTBLAdMobMessageNoAdReady]];
        return;
    }
    // Shown once: a second present fails even before the SDK reports this one presented
    self.isAdReady = NO;
    if (![TBLAdMobInterstitialSlot isCurrentAd:self]) {
        // Replaced by a newer load: showing would open the newer ad
        [self failShowWithError:
                  [TBLAdMobError taboolaSdkErrorWithMessage:kTBLAdMobMessageNoInterstitialToShow]];
        return;
    }
    @try {
        self.showRequested = YES;
        [TBLAdMobInterstitialSlot retainAdOnScreen:self];
        [self.page showInterstitial];
    } @catch (NSException *exception) {
        self.showRequested = NO;
        [self failShowWithError:[TBLAdMobError unexpectedErrorWithException:exception]];
        [self releasePage];
    }
}

#pragma mark - TBLClassicInterstitialDelegate

- (void)interstitialDidLoadAd {
    if (self.didReportLoadResult) {
        return;
    }
    self.didReportLoadResult = YES;
    self.isAdReady = YES;
    // Claimed on fill, so a newer load with no fill leaves the earlier ad ready
    [TBLAdMobInterstitialSlot replaceWithAd:self];
    [self settleLoadWithAd:self error:nil];
}

- (void)interstitialDidFailToLoadAdWithError:(NSString *)error {
    if (!self.didReportLoadResult) {
        [self failLoadWithError:[TBLAdMobError taboolaSdkErrorWithMessage:error]];
    } else if (self.showRequested) {
        self.showRequested = NO;
        [self failShowWithError:[TBLAdMobError taboolaSdkErrorWithMessage:error]];
    } else {
        DLog(LogLevelWarning, @"%@ Interstitial error after load result ignored: %@", kTBLAdMobLogPrefix, error);
        return;
    }
    // Posted: the SDK can report a failure from inside initInterstitial / loadInterstitial
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf releasePage];
    });
}

- (void)interstitialWillPresent {
    [[self eventDelegateForEvent:kTBLAdMobEventWillPresent] willPresentFullScreenView];
}

- (void)interstitialDidPresent {
    self.showRequested = NO;
    self.presented = YES;
    [[self eventDelegateForEvent:kTBLAdMobEventImpression] reportImpression];
}

- (void)interstitialDidReceiveTapEvent {
    [[self eventDelegateForEvent:kTBLAdMobEventClick] reportClick];
}

- (void)interstitialWillDismiss {
    [[self eventDelegateForEvent:kTBLAdMobEventWillDismiss] willDismissFullScreenView];
}

- (void)interstitialDidDismiss {
    self.presented = NO;
    [[self eventDelegateForEvent:kTBLAdMobEventDismiss] didDismissFullScreenView];
    // Posted so the interstitial controller finishes its own teardown first
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf releasePage];
    });
}

#pragma mark - Lifecycle

/// Dropping the page frees its interstitial unit and controller (TBLClassicPage tears them down
/// on dealloc; -reset skips them).
- (void)releasePage {
    self.page = nil;
    [TBLAdMobInterstitialSlot releaseAd:self];
}

#pragma mark - Results

/// AdMob's completion handler accepts exactly one call and returns the event delegate
- (void)settleLoadWithAd:(nullable id<GADMediationInterstitialAd>)ad error:(nullable NSError *)error {
    if (!self.loadCompletion) {
        return;
    }
    GADMediationInterstitialLoadCompletionHandler completion = self.loadCompletion;
    self.loadCompletion = nil;
    self.eventDelegate = completion(ad, error);
    if (self.loadSettledHandler) {
        self.loadSettledHandler(self);
    }
}

- (void)failLoadWithError:(NSError *)error {
    if (self.didReportLoadResult) {
        return;
    }
    self.didReportLoadResult = YES;
    [self settleLoadWithAd:nil error:error];
}

- (void)failShowWithError:(NSError *)error {
    self.isAdReady = NO;
    [[self eventDelegateForEvent:kTBLAdMobEventPresentFailure] didFailToPresentWithError:error];
}

/// Nil, with a warning, before the load succeeded: there is no AdMob ad to report to yet.
- (nullable id<GADMediationInterstitialAdEventDelegate>)eventDelegateForEvent:(NSString *)event {
    if (!self.eventDelegate) {
        DLog(LogLevelWarning, @"%@ Interstitial %@ before the ad loaded; ignored", kTBLAdMobLogPrefix, event);
    }
    return self.eventDelegate;
}

@end

NS_ASSUME_NONNULL_END

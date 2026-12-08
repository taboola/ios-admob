//
//  TBLAdMobBannerAd.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "TBLAdMobBannerAd.h"

#import "TBLAdMobBootstrap.h"
#import "TBLAdMobConfig.h"
#import "TBLAdMobBannerSlotView.h"
#import "TBLAdMobConstants.h"
#import "TBLAdMobError.h"

#if __has_include(<TaboolaSDK/TaboolaSDK.h>)
#import <TaboolaSDK/TaboolaSDK.h>
#else
#import "TaboolaSDK.h"
#endif

NS_ASSUME_NONNULL_BEGIN

// Taboola serves a 320x50 banner. It fits GADAdSizeBanner and anchored adaptive slots, which are
// full width and 50-90pt high; anything else (medium rectangle, large or inline adaptive banners) is
// rejected so AdMob moves on to the next source instead of showing a clipped ad. The rule is the
// Android adapter's: any slot at least 320 wide and 50-90 high passes, so a 468x60 or 728x90 slot
// shows the 320x50 ad centred on the banner background.
static const CGFloat kTBLAdMobMinSlotWidth = 320;
static const CGFloat kTBLAdMobMinSlotHeight = 50;
static const CGFloat kTBLAdMobMaxSlotHeight = 90;

@interface TBLAdMobBannerAd () <TBLClassicBannerDelegate>

@property (nonatomic, strong, readonly) GADMediationBannerAdConfiguration *adConfiguration;
@property (nonatomic, copy, nullable) GADMediationBannerLoadCompletionHandler loadCompletion;
/// Set when the load succeeds; impressions and clicks are reported through it.
/// Weak, as in Google's own adapters: AdMob owns it, and it may hold the ad.
@property (nonatomic, weak, nullable) id<GADMediationBannerAdEventDelegate> eventDelegate;

// The SDK holds its delegates weakly; this object keeps the page and unit alive
@property (nonatomic, strong, nullable) TBLClassicPage *page;
@property (nonatomic, strong, nullable) TBLClassicBannerUnit *bannerUnit;
@property (nonatomic, strong, nullable) UIView *slotView;

// One load result and one impression per AdMob request
@property (nonatomic, assign) BOOL didReportLoadResult;
@property (nonatomic, assign) BOOL didReportImpression;

@end

@implementation TBLAdMobBannerAd

@synthesize loadSettledHandler = _loadSettledHandler;

- (instancetype)initWithAdConfiguration:(GADMediationBannerAdConfiguration *)adConfiguration
                      completionHandler:(GADMediationBannerLoadCompletionHandler)completionHandler {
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

    CGSize slotSize = CGSizeFromGADAdSize(self.adConfiguration.adSize);
    if (![self isSupportedSlotSize:slotSize]) {
        [self failLoadWithError:[TBLAdMobError adapterErrorWithCode:TBLAdMobErrorUnsupportedSize
                                                            message:kTBLAdMobMessageUnsupportedSize]];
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
        [weakSelf startFetchWithConfig:config slotSize:slotSize];
    });
}

- (void)startFetchWithConfig:(TBLAdMobConfig *)config slotSize:(CGSize)slotSize {
    @try {
        self.page = [[TBLClassicPage alloc] initWithPageType:config.pageType
                                                     pageUrl:config.pageUrl
                                                    delegate:self
                                                  scrollView:nil];
        self.bannerUnit = [self.page createBannerWithPlacement:config.placementName
                                                          mode:config.mode
                                                      delegate:self];
        // Marked as mediated before the fetch: AdMob refreshes the slot with new requests, so the banner
        // never runs Taboola's own refresh (ads AdMob wouldn't count), and it reports the remote kill
        // switch as a load failure ("Banner kill switch is on") so AdMob moves on instead of waiting
        // for its timeout.
        self.bannerUnit.extraProperties = @{kTBLAdMobMediatedViaKey : kTBLAdMobMediatedViaValue};
        __weak typeof(self) weakSelf = self;
        self.slotView = [[TBLAdMobBannerSlotView alloc] initWithSlotSize:slotSize
                                                              bannerView:self.bannerUnit
                                                            onFirstShown:^{
                                                                [weakSelf reportImpression];
                                                            }];
        [self.bannerUnit fetchContent];
    } @catch (NSException *exception) {
        [self failLoadWithError:[TBLAdMobError unexpectedErrorWithException:exception]];
    }
}

/// GADAdSize width and height are in points.
- (BOOL)isSupportedSlotSize:(CGSize)slotSize {
    return slotSize.width >= kTBLAdMobMinSlotWidth && slotSize.height >= kTBLAdMobMinSlotHeight
           && slotSize.height <= kTBLAdMobMaxSlotHeight;
}

#pragma mark - GADMediationBannerAd

- (UIView *)view {
    // AdMob only calls this after a successful load, but the protocol is nonnull.
    if (!self.slotView) {
        self.slotView = [[UIView alloc] initWithFrame:CGRectZero];
    }
    return self.slotView;
}

#pragma mark - TBLClassicPageDelegate

- (void)adDidReceiveSuccess:(TBLClassicUnit *)classicUnit {
    if (self.didReportLoadResult) {
        return;
    }
    self.didReportLoadResult = YES;
    [self settleLoadWithAd:self error:nil];
}

- (void)classicUnit:(UIView *)classicUnit
    didFailToLoadPlacementName:(NSString *)placementName
                  errorMessage:(NSString *)error {
    if (self.didReportLoadResult) {
        DLog(LogLevelDebug, @"%@ Banner error after load result ignored: %@", kTBLAdMobLogPrefix, error);
        return;
    }
    [self failLoadWithError:[TBLAdMobError taboolaSdkErrorWithMessage:error]];
}

- (BOOL)classicUnit:(UIView *)classicUnit
    didClickPlacementName:(NSString *)placementName
                   itemId:(NSString *)itemId
                 clickUrl:(NSString *)clickUrl
                isOrganic:(BOOL)organic
               customData:(NSDictionary *)customData {
    [[self eventDelegateForEvent:kTBLAdMobEventClick] reportClick];
    return YES;  // Taboola keeps ownership of the click-through
}

#pragma mark - TBLClassicBannerDelegate

/// Fires right after load success, not on viewability, so it isn't the AdMob impression:
/// TBLAdMobBannerSlotView reports that the first time the banner is on screen.
- (void)bannerDidShow {
}

#pragma mark - Impression

/// One impression per AdMob request, the first time the banner is on screen.
- (void)reportImpression {
    if (self.didReportImpression) {
        return;
    }
    self.didReportImpression = YES;
    [[self eventDelegateForEvent:kTBLAdMobEventImpression] reportImpression];
}

#pragma mark - Load result

/// AdMob's completion handler accepts exactly one call and returns the event delegate
- (void)settleLoadWithAd:(nullable id<GADMediationBannerAd>)ad error:(nullable NSError *)error {
    if (!self.loadCompletion) {
        return;
    }
    GADMediationBannerLoadCompletionHandler completion = self.loadCompletion;
    self.loadCompletion = nil;
    self.eventDelegate = completion(ad, error);
    if (self.loadSettledHandler) {
        self.loadSettledHandler(self);
    }
}

- (void)failLoadWithError:(NSError *)error {
    self.didReportLoadResult = YES;
    [self settleLoadWithAd:nil error:error];
}

/// Nil, with a warning, before the load succeeded: there is no AdMob ad to report to yet.
- (nullable id<GADMediationBannerAdEventDelegate>)eventDelegateForEvent:(NSString *)event {
    if (!self.eventDelegate) {
        DLog(LogLevelWarning, @"%@ Banner %@ before the ad loaded; ignored", kTBLAdMobLogPrefix, event);
    }
    return self.eventDelegate;
}

@end

NS_ASSUME_NONNULL_END

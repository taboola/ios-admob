//
//  TBLAdMobBannerSlotView.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "TBLAdMobBannerSlotView.h"

NS_ASSUME_NONNULL_BEGIN

/// Taboola serves a 320x50 banner.
static const CGFloat kTBLAdMobBannerHeight = 50;

/// The banner counts as seen once at least half of it is on screen (the IAB viewability pixel rule).
static const CGFloat kTBLAdMobMinVisibleAreaDivisor = 2;

/// How often the on-screen check runs until the banner is first seen, e.g. once it's scrolled into view.
static const NSInteger kTBLAdMobOnScreenChecksPerSecond = 10;

/// Below this alpha a view counts as invisible.
static const CGFloat kTBLAdMobMinVisibleAlpha = 0.01;

/// Display-link target that holds the slot weakly: CADisplayLink retains its target, and the slot
/// owns the link.
@interface TBLAdMobOnScreenCheckTarget : NSObject
@property (nonatomic, weak, nullable) TBLAdMobBannerSlotView *slotView;
@end

@interface TBLAdMobBannerSlotView ()
@property (nonatomic, assign) CGSize contentSize;
@property (nonatomic, copy, nullable) void (^onFirstShown)(void);
@property (nonatomic, strong, nullable) CADisplayLink *onScreenCheck;
@property (nonatomic, assign) BOOL shownReported;
- (void)reportIfOnScreen;
@end

@implementation TBLAdMobOnScreenCheckTarget

- (void)tick:(CADisplayLink *)displayLink {
    [self.slotView reportIfOnScreen];
}

@end

@implementation TBLAdMobBannerSlotView

- (instancetype)initWithSlotSize:(CGSize)slotSize
                      bannerView:(UIView *)bannerView
                    onFirstShown:(void (^)(void))onFirstShown {
    CGSize contentSize = CGSizeMake(slotSize.width, MIN(kTBLAdMobBannerHeight, slotSize.height));
    self = [super initWithFrame:CGRectMake(0, 0, contentSize.width, contentSize.height)];
    if (self) {
        _contentSize = contentSize;
        _onFirstShown = [onFirstShown copy];
        self.autoresizingMask = UIViewAutoresizingFlexibleWidth;
        self.clipsToBounds = YES;
        self.backgroundColor = [UIColor clearColor];

        // The Taboola unit pins its width, centerX and height to this view when added
        [self addSubview:bannerView];
        [bannerView.centerYAnchor constraintEqualToAnchor:self.centerYAnchor].active = YES;
    }
    return self;
}

- (void)dealloc {
    [_onScreenCheck invalidate];
}

- (CGSize)intrinsicContentSize {
    return self.contentSize;
}

#pragma mark - On-screen check

// Checks only while in a window and not yet reported; resumes if it's re-added before it was seen
- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (self.window && !self.shownReported) {
        [self startOnScreenCheck];
    } else {
        [self stopOnScreenCheck];
    }
}

- (void)startOnScreenCheck {
    if (self.onScreenCheck) {
        return;
    }
    TBLAdMobOnScreenCheckTarget *target = [[TBLAdMobOnScreenCheckTarget alloc] init];
    target.slotView = self;
    self.onScreenCheck = [CADisplayLink displayLinkWithTarget:target selector:@selector(tick:)];
    self.onScreenCheck.preferredFramesPerSecond = kTBLAdMobOnScreenChecksPerSecond;
    [self.onScreenCheck addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
}

- (void)stopOnScreenCheck {
    [self.onScreenCheck invalidate];
    self.onScreenCheck = nil;
}

- (void)reportIfOnScreen {
    if (self.shownReported || !self.isOnScreen) {
        return;
    }
    self.shownReported = YES;
    [self stopOnScreenCheck];
    void (^onFirstShown)(void) = self.onFirstShown;
    self.onFirstShown = nil;
    if (onFirstShown) {
        onFirstShown();
    }
}

/// Visible up the view hierarchy, with at least half of its area inside the window and inside
/// every clipping ancestor.
- (BOOL)isOnScreen {
    UIWindow *window = self.window;
    CGFloat totalArea = CGRectGetWidth(self.bounds) * CGRectGetHeight(self.bounds);
    if (!window || totalArea <= 0) {
        return NO;
    }
    CGRect visibleRect = [self convertRect:self.bounds toView:nil];
    for (UIView *view = self; view; view = view.superview) {
        if (view.isHidden || view.alpha < kTBLAdMobMinVisibleAlpha) {
            return NO;
        }
        if (view.clipsToBounds && ![view isEqual:self]) {
            visibleRect = CGRectIntersection(visibleRect, [view convertRect:view.bounds toView:nil]);
        }
    }
    visibleRect = CGRectIntersection(visibleRect, window.bounds);
    if (CGRectIsNull(visibleRect)) {
        return NO;
    }
    CGFloat visibleArea = CGRectGetWidth(visibleRect) * CGRectGetHeight(visibleRect);
    return visibleArea * kTBLAdMobMinVisibleAreaDivisor >= totalArea;
}

@end

NS_ASSUME_NONNULL_END

//
//  TBLAdMobBannerSlotView.h
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// Holds the Taboola banner at the slot AdMob requested: the slot's exact width (the banner's
/// background spans it, the ad is centred) at the banner's own height, at most the slot's.
///
/// It also calls @c onFirstShown once, the first time it is on screen (in a window, not hidden and
/// at least half visible), so AdMob counts the impression when the banner is seen, not when it
/// loads.
@interface TBLAdMobBannerSlotView : UIView

/// @param onFirstShown Called once, on the main thread, the first time the slot is on screen.
- (instancetype)initWithSlotSize:(CGSize)slotSize
                      bannerView:(UIView *)bannerView
                    onFirstShown:(void (^)(void))onFirstShown;

- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END

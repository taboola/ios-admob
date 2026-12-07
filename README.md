# Taboola AdMob Adapter (iOS)

Adapter for serving Taboola **banner** and **interstitial** ads through Google AdMob mediation
using the Custom Events mechanism.

It behaves like the Taboola Android AdMob adapter: same dashboard JSON, same error codes, same
format rules.

AdMob instantiates a single adapter class, `GADMediationAdapterTaboola`, by class name from the
dashboard Custom Event configuration and calls the load method for the ad unit's format. The app
never talks to the adapter directly.

## Requirements

- iOS 15+ for the app (TaboolaSDK's minimum). The adapter pod itself declares iOS 13, Google Mobile
  Ads 13.x's minimum; the Swift package declares iOS 15, since TaboolaSDK's package does
- TaboolaSDK 4.3.2 or later (the first release where a banner with the `mediatedVia` extra property
  keeps Taboola's own refresh out of the AdMob slot and reports the banner kill switch to AdMob)
- Google Mobile Ads SDK 13.x
- The host app *may* call `[Taboola initWithPublisherInfo:]` itself; if it hasn't, the adapter
  registers the publisher from the dashboard `publisher_id` when AdMob starts
  (`[GADMobileAds startWithCompletionHandler:]`). A publisher the app registered always wins; a
  different dashboard `publisher_id` is logged as a warning.

## Integration

### Swift Package Manager

In Xcode, **File → Add Package Dependencies…**, enter `https://github.com/taboola/ios-admob` and add
the `TaboolaSDK-AdMob` library to the app target. It brings in TaboolaSDK
(`taboola-spm-ios-sdk`) and Google Mobile Ads (`swift-package-manager-google-mobile-ads`).

Or in `Package.swift`:

```swift
.package(url: "https://github.com/taboola/ios-admob", from: "1.0.0")
```

Add `-ObjC` to the app target's **Other Linker Flags**, as Google's Swift package requires. AdMob
finds the adapter by class name only, so without the flag the linker drops `GADMediationAdapterTaboola`
from the static library and the Custom Event fails to load.

### CocoaPods

```ruby
pod 'TaboolaSDK'
pod 'Google-Mobile-Ads-SDK'
pod 'TaboolaSDK-AdMob'
```

### Start AdMob

```objc
// Start AdMob early: the adapter registers the Taboola publisher at this point, so the first ad
// request only has to fetch the ad.
[GADMobileAds.sharedInstance startWithCompletionHandler:nil];
```

Load and show ads through the regular AdMob API (`GADBannerView`, `GADInterstitialAd`).

## AdMob dashboard configuration

For each banner or interstitial ad unit that should include Taboola:

1. **Ad unit → Mediation → Add custom event**.
2. Set the **Class Name** to `GADMediationAdapterTaboola` (the same for banner and interstitial).
3. Set the **Parameter** field to the Taboola configuration JSON:
   ```json
   {
     "publisher_id": "your-taboola-publisher-id",
     "placement_name": "your-placement-name",
     "page_url": "https://example.com/article",
     "page_type": "article",
     "mode": "your-rendering-mode",
     "custom_segment": "your-custom-segment"
   }
   ```
4. Set a **Manual eCPM** for the Custom Event. AdMob orders the waterfall by it, so it decides how
   often Taboola is asked before other sources.

The JSON is identical to the Android adapter's, so one blob serves both platforms.

| Parameter | Required | Default | Description |
|---|---|---|---|
| `publisher_id` | Yes | — | Taboola publisher ID |
| `placement_name` | Yes | — | Taboola placement name |
| `page_url` | Yes | — | Page URL providing content context |
| `page_type` | Yes | — | Taboola page type, e.g. `article` |
| `mode` | Yes | — | Taboola rendering mode configured for the placement |
| `custom_segment` | No | — | Custom segment for interstitials; not used by banners |

Missing required parameters (or a Parameter that isn't valid JSON) fail the load with error `101`.

### Privacy ad partners

The Taboola SDK reads consent from the app's consent platform itself (IAB TCF, GPP, US Privacy in
`NSUserDefaults`). Taboola isn't in AdMob's commonly used ad partners, so add it for both regions;
otherwise users there can't consent to Taboola, and Taboola serves non-personalized ads only:

1. **European regulations:** Privacy & messaging → European regulations → Settings → Review your ad
   partners → Edit, select **Taboola** (vendor ID 42), Confirm, Save.
2. **US state regulations:** Privacy & messaging → US state regulations → Settings → Review your ad
   partners → Edit, select **Taboola**, Confirm, Save.

With another consent platform, add Taboola (IAB vendor ID 42) to its vendor list. AdMob's
request-level TFCD / TFUA / NPA settings are not forwarded.

## Supported formats

| Format | AdMob protocol | Taboola unit |
|---|---|---|
| Banner (320x50, see below) | `GADMediationBannerAd` | `TBLClassicBannerUnit` |
| Interstitial | `GADMediationInterstitialAd` | `TBLClassicPage` interstitial |

Native, rewarded and open bidding are not supported in this release.

### Banner sizes

Taboola serves a 320x50 banner. Add the Taboola Custom Event only to ad units requested as
`GADAdSizeBanner` or a full-width anchored adaptive banner: the adapter accepts slots at least 320pt
wide and 50–90pt high. Other sizes (e.g. 300x250, a large banner, or an inline adaptive banner) fail
the load with `105`, so AdMob moves on to the next source instead of showing a clipped banner. The
view handed to AdMob takes the slot's width, with the banner's background across it and the ad
centred, at the banner's own height.

### Orientation changes

Like AdMob's own banners, a Taboola banner keeps the size it was requested with. For an adaptive
banner, follow Google's guidance and request a new banner after the orientation changes, sized for
the new width. A fixed `GADAdSizeBanner` doesn't need a reload.

### Banner impressions and refresh

One impression per banner request, the first time the banner is on screen (in a window, not hidden
and at least half visible). A banner that loads but is never seen, e.g. one below the fold that is
never scrolled to, reports no AdMob impression. AdMob owns refresh: each AdMob refresh is a new request,
and Taboola's own banner auto-refresh is always off for AdMob banners, whatever remote config
`bannerAutoRefreshInterval` says. With the remote banner kill switch on, a banner load fails at once
("Banner kill switch is on") so AdMob moves on.

### One interstitial at a time

The adapter holds one Taboola interstitial at a time. Loading a new interstitial that Taboola fills
replaces an earlier one that wasn't shown yet: if it was still loading it fails to load, and if it
had loaded, the adapter stops reporting it as ready and presenting it fails with `104`. An
interstitial on screen is never affected. Show each interstitial before loading the next one. An
interstitial is shown once; presenting it again fails with `104`.

The SDK presents the interstitial on the top-most view controller; the view controller AdMob passes
to `presentFromViewController:` isn't used.

## Error codes

Reported as `NSError`, following Google's mediation adapters: failures the adapter detects itself
use domain `com.taboola.taboola_admob`; failures the Taboola SDK reports use
`com.taboola.android` with code `0` and the SDK's message (the SDK reports errors as messages only).
Nothing is ever thrown into the app; AdMob moves on to the next ad source.

| Code | Domain | Meaning |
|---|---|---|
| 101 | `com.taboola.taboola_admob` | Missing required parameter(s) |
| 102 | `com.taboola.taboola_admob` | Taboola SDK not available |
| 103 | `com.taboola.taboola_admob` | Unexpected error in the adapter |
| 104 | `com.taboola.taboola_admob` | Present failed: no ad ready, or already shown |
| 105 | `com.taboola.taboola_admob` | Unsupported banner size (only `GADAdSizeBanner` and anchored adaptive) |
| 0 | `com.taboola.android` | Reported by the Taboola SDK (e.g. no fill, an interstitial replaced by a newer one); the message carries the reason |

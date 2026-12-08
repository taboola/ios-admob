# Taboola AdMob Adapter (iOS)

Serves Taboola **banner** and **interstitial** ads through Google AdMob mediation, as an AdMob
Custom Event. The app loads and shows ads through the regular AdMob API; it never talks to the
adapter directly.

## Requirements

- iOS 15+ (TaboolaSDK's minimum)
- TaboolaSDK 4.3.2 or later
- Google Mobile Ads SDK 13.x

## Integration

### Swift Package Manager

In Xcode, **File → Add Package Dependencies…**, enter `https://github.com/taboola/ios-admob` and add
the `TaboolaSDK-AdMob` library to the app target. It brings in TaboolaSDK and Google Mobile Ads.

Or in `Package.swift`:

```swift
.package(url: "https://github.com/taboola/ios-admob", from: "1.0.0")
```

Add `-ObjC` to the app target's **Other Linker Flags**, as Google's Swift package requires. AdMob
finds the adapter by class name only, so without the flag the linker drops
`GADMediationAdapterTaboola` and the Custom Event fails to load.

### CocoaPods

```ruby
pod 'TaboolaSDK'
pod 'Google-Mobile-Ads-SDK'
pod 'TaboolaSDK-AdMob'
```

### Start AdMob

```objc
// Start AdMob early: the adapter registers the Taboola publisher at this point.
[GADMobileAds.sharedInstance startWithCompletionHandler:nil];
```

Calling `[Taboola initWithPublisherInfo:]` yourself is optional; a publisher the app registers
takes precedence over the dashboard `publisher_id`.

## AdMob dashboard configuration

For each banner or interstitial ad unit that should include Taboola, add a Custom Event:

1. **Class Name:** `GADMediationAdapterTaboola` (the same for banner and interstitial).
2. **Parameter:** the Taboola configuration JSON:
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
3. **Manual eCPM:** AdMob orders the waterfall by it.

| Parameter | Required | Description |
|---|---|---|
| `publisher_id` | Yes | Taboola publisher ID |
| `placement_name` | Yes | Taboola placement name |
| `page_url` | Yes | Page URL providing content context |
| `page_type` | Yes | Taboola page type, e.g. `article` |
| `mode` | Yes | Taboola rendering mode configured for the placement |
| `custom_segment` | No | Custom segment for interstitials; not used by banners |

### Privacy

The Taboola SDK reads consent from the app's consent platform (IAB TCF, GPP, US Privacy). With
AdMob's consent messages, add **Taboola** (IAB vendor ID 42) to the ad partners under Privacy &
messaging → European regulations and US state regulations; otherwise Taboola serves
non-personalized ads only.

## Supported formats

| Format | Notes |
|---|---|
| Banner | 320x50. Use `GADAdSizeBanner` or a full-width anchored adaptive banner; other sizes fail with `105`. |
| Interstitial | One loaded interstitial at a time: show each one before loading the next. |

Native, rewarded and open bidding are not supported.

## Error codes

| Code | Domain | Meaning |
|---|---|---|
| 101 | `com.taboola.taboola_admob` | Missing required parameter(s), or the Parameter isn't valid JSON |
| 102 | `com.taboola.taboola_admob` | Taboola SDK not available |
| 103 | `com.taboola.taboola_admob` | Unexpected error in the adapter |
| 104 | `com.taboola.taboola_admob` | Present failed: no ad ready, or already shown |
| 105 | `com.taboola.taboola_admob` | Unsupported banner size |
| 0 | `com.taboola.android` | Reported by the Taboola SDK (e.g. no fill); the message carries the reason |

Load errors reach the app as they are. A present failure reaches the app as AdMob's
`GADPresentationErrorMediation` (code `22`), with the adapter's error as its
`NSUnderlyingErrorKey`.

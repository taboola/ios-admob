Pod::Spec.new do |s|

  s.name                = 'TaboolaSDK-AdMob'
  s.version             = '1.0.0'
  s.summary             = 'TaboolaSDK adapter for Google AdMob mediation'
  s.description         = 'Lets publishers using Google AdMob mediation serve Taboola banner and interstitial ads as a Custom Event.'
  s.homepage            = 'https://www.taboola.com'
  s.license             = { :type => 'Taboola Mobile SDK License', :file => 'LICENSE' }
  s.author              = { 'Taboola' => 'mobile-sdk@taboola.com' }

  # GoogleMobileAds 13.x requires iOS 13. TaboolaSDK itself requires iOS 15, so apps installing both need iOS 15.
  s.platform            = :ios, '13.0'
  s.source              = { :git => 'https://github.com/taboola/ios-admob.git', :tag => s.version.to_s }

  s.static_framework    = true
  s.source_files        = 'TBLAdMobAdapter/**/*.{h,m}'
  # Only the class publishers configure in the AdMob dashboard is public; everything else is internal.
  s.public_header_files = 'TBLAdMobAdapter/include/GADMediationAdapterTaboola.h'

  # 4.3.2 is the first TaboolaSDK where a banner honours the mediatedVia extra property.
  s.dependency 'TaboolaSDK', '>= 4.3.2'
  s.dependency 'Google-Mobile-Ads-SDK', '~> 13.0'

end

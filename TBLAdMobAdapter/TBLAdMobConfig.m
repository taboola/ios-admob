//
//  TBLAdMobConfig.m
//  TaboolaSDK-AdMob
//
//  Copyright © 2026 Taboola. All rights reserved.
//

#import "TBLAdMobConfig.h"

#import "TBLAdMobConstants.h"

#if __has_include(<TaboolaSDK/TaboolaSDK.h>)
#import <TaboolaSDK/TaboolaSDK.h>
#else
#import "TaboolaSDK.h"
#endif

NS_ASSUME_NONNULL_BEGIN

@interface TBLAdMobConfig ()

@property (nonatomic, copy, readwrite) NSString *publisherId;
@property (nonatomic, copy, readwrite) NSString *placementName;
@property (nonatomic, copy, readwrite) NSString *pageUrl;
@property (nonatomic, copy, readwrite) NSString *pageType;
@property (nonatomic, copy, readwrite) NSString *mode;
@property (nonatomic, copy, readwrite, nullable) NSString *customSegment;

@end

@implementation TBLAdMobConfig

+ (instancetype)configFromCredentials:(GADMediationCredentials *)credentials {
    NSString *parameter = [self stringFromDictionary:credentials.settings
                                                 key:kTBLAdMobCredentialParameterKey];
    NSDictionary *dictionary = [self jsonObjectFromString:parameter] ?: @{};

    TBLAdMobConfig *config = [[TBLAdMobConfig alloc] init];
    config.publisherId = [self stringFromDictionary:dictionary key:kTBLAdMobKeyPublisherId] ?: @"";
    config.placementName =
        [self stringFromDictionary:dictionary key:kTBLAdMobKeyPlacementName] ?: @"";
    config.pageUrl = [self stringFromDictionary:dictionary key:kTBLAdMobKeyPageUrl] ?: @"";
    config.pageType = [self stringFromDictionary:dictionary key:kTBLAdMobKeyPageType] ?: @"";
    config.mode = [self stringFromDictionary:dictionary key:kTBLAdMobKeyMode] ?: @"";

    NSString *segment = [self stringFromDictionary:dictionary key:kTBLAdMobKeyCustomSegment];
    config.customSegment = segment.length ? segment : nil;

    return config;
}

/// custom_segment is optional; every other field is required.
- (BOOL)isValid {
    return self.publisherId.length > 0 && self.placementName.length > 0 && self.pageUrl.length > 0
           && self.pageType.length > 0 && self.mode.length > 0;
}

#pragma mark - Parsing helpers

/// Returns the value only when it really is a string — a dashboard value can arrive as a number,
/// and sending -length to an NSNumber would crash the publisher's app.
+ (nullable NSString *)stringFromDictionary:(nullable NSDictionary *)dictionary
                                        key:(NSString *)key {
    id value = dictionary[key];
    return [value isKindOfClass:[NSString class]] ? (NSString *)value : nil;
}

+ (nullable NSDictionary *)jsonObjectFromString:(nullable NSString *)string {
    if (!string.length) {
        return nil;
    }
    NSData *data = [string dataUsingEncoding:NSUTF8StringEncoding];
    id json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
    if (![json isKindOfClass:[NSDictionary class]]) {
        // Every key then reads as missing and the load fails with 101
        DLog(LogLevelWarning, @"%@ Taboola Custom Event Parameter is not a valid JSON object", kTBLAdMobLogPrefix);
        return nil;
    }
    return (NSDictionary *)json;
}

@end

NS_ASSUME_NONNULL_END

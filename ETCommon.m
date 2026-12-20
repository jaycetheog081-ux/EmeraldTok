//
//  ETCommon.m
//  EmeraldTok — shared preferences, colours, fonts, region tables.
//

#import "ETCommon.h"
#import <CoreFoundation/CoreFoundation.h>
#import <dispatch/dispatch.h>

NSString *const ETDomain = @"com.emerald.emeraldtok";
NSString *const ETChangedNotificationName = @"com.emerald.emeraldtok/changed";

static NSDictionary *gPrefsCache = nil;
static NSUserDefaults *ETDefaults(void) {
    static NSUserDefaults *defaults = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        defaults = [[NSUserDefaults alloc] initWithSuiteName:ETDomain];
    });
    return defaults;
}

static NSDictionary<NSString *, id> *ETDefaultValues(void) {
    static NSDictionary *defaults = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        defaults = @{
            kETEnabled: @YES,
            kETShowButton: @YES,
            kETLockSettings: @NO,
            kETKeepAwake: @NO,
            kETHapticsOff: @NO,
            kETFontEnabled: @NO,
            kETFontFamily: @"System (SF)",
            kETFontBold: @NO,
            kETFontScale: @1.0,
            kETAccentEnabled: @NO,
            kETAccentHex: @"#52F2A6",
            kETBrandRemap: @NO,
            kETStyle: @0,
            kETTabBarEnabled: @NO,
            kETTabBarHex: @"#081F1B",
            kETTabBarTintHex: @"#52F2A6",
            kETTabBarTranslucent: @NO,
            kETNavBarEnabled: @NO,
            kETNavBarHex: @"#071B18",
            kETNavBarTintHex: @"#52F2A6",
            kETHideTab1: @NO,
            kETHideTab2: @NO,
            kETHideTab3: @NO,
            kETHideTab4: @NO,
            kETHideTab5: @NO,
            kETHideTabBar: @NO,
            kETHideLabelsEnabled: @NO,
            kETHideTokens: @"Sponsored, Promoted",
            kETPlaybackEnabled: @NO,
            kETPlaybackSpeed: @1.0,
            kETLoopVideo: @NO,
            kETMuted: @NO,
            kETRegionEnabled: @NO,
            kETRegion: @"US",
            kETButtonX: @0.92,
            kETButtonY: @0.78,
            kETButtonScale: @1.0,
        };
    });
    return defaults;
}

void ETReloadPrefs(void) {
    NSDictionary *persisted = [ETDefaults() persistentDomainForName:ETDomain];
    NSMutableDictionary *merged = [ETDefaultValues() mutableCopy];
    if (persisted) [merged addEntriesFromDictionary:persisted];
    gPrefsCache = [merged copy];
}

id ETValue(NSString *key) {
    if (gPrefsCache == nil) ETReloadPrefs();
    id value = gPrefsCache[key];
    if (value == nil) value = ETDefaultValues()[key];
    return value;
}

BOOL ETBool(NSString *key) {
    id value = ETValue(key);
    return [value respondsToSelector:@selector(boolValue)] ? [value boolValue] : NO;
}

NSInteger ETInteger(NSString *key) {
    id value = ETValue(key);
    return [value respondsToSelector:@selector(integerValue)] ? [value integerValue] : 0;
}

double ETDouble(NSString *key) {
    id value = ETValue(key);
    return [value respondsToSelector:@selector(doubleValue)] ? [value doubleValue] : 0.0;
}

NSString *ETString(NSString *key) {
    id value = ETValue(key);
    if ([value isKindOfClass:[NSString class]]) return value;
    return value ? [value description] : @"";
}

void ETPostChanged(void) {
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(),
                                         (__bridge CFStringRef)ETChangedNotificationName,
                                         NULL, NULL, YES);
}

void ETSetPref(NSString *key, id value) {
    NSUserDefaults *defaults = ETDefaults();
    if (value == nil) {
        [defaults removeObjectForKey:key];
    } else {
        [defaults setObject:value forKey:key];
    }
    [defaults synchronize];
    ETReloadPrefs();
    ETPostChanged();
}

void ETResetAllPrefs(void) {
    NSUserDefaults *defaults = ETDefaults();
    [defaults removePersistentDomainForName:ETDomain];
    [defaults synchronize];
    ETReloadPrefs();
    ETPostChanged();
}

BOOL ETTweakOn(void) {
    return ETBool(kETEnabled);
}

// MARK: - Colours

BOOL ETHexToRGB(NSString *input, CGFloat *r, CGFloat *g, CGFloat *b) {
    if (![input isKindOfClass:[NSString class]]) return NO;
    NSString *hex = [[input stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] stringByReplacingOccurrencesOfString:@"#" withString:@""];
    if (hex.length == 3) {
        hex = [NSString stringWithFormat:@"%@%@%@%@%@%@",
               [hex substringWithRange:NSMakeRange(0, 1)], [hex substringWithRange:NSMakeRange(0, 1)],
               [hex substringWithRange:NSMakeRange(1, 1)], [hex substringWithRange:NSMakeRange(1, 1)],
               [hex substringWithRange:NSMakeRange(2, 1)], [hex substringWithRange:NSMakeRange(2, 1)]];
    }
    if (hex.length != 6) return NO;
    unsigned int value = 0;
    NSScanner *scanner = [NSScanner scannerWithString:hex];
    if (![scanner scanHexInt:&value] || !scanner.isAtEnd) return NO;
    if (r) *r = ((value >> 16) & 0xFF) / 255.0;
    if (g) *g = ((value >> 8) & 0xFF) / 255.0;
    if (b) *b = (value & 0xFF) / 255.0;
    return YES;
}

NSString *ETNormalizeHex(NSString *input) {
    CGFloat r = 0, g = 0, b = 0;
    if (!ETHexToRGB(input, &r, &g, &b)) return input ?: @"";
    return [NSString stringWithFormat:@"#%02X%02X%02X",
            (int)lround(r * 255.0), (int)lround(g * 255.0), (int)lround(b * 255.0)];
}

UIColor *ETColorFromHex(NSString *hex, UIColor *fallback) {
    CGFloat r = 0, g = 0, b = 0;
    if (!ETHexToRGB(hex, &r, &g, &b)) return fallback;
    return [UIColor colorWithRed:r green:g blue:b alpha:1.0];
}

UIColor *ETAccentColor(void) {
    return ETColorFromHex(ETString(kETAccentHex), [UIColor colorWithRed:0.322 green:0.949 blue:0.651 alpha:1.0]);
}

// TikTok brand pink #FE2C55 and cyan #25F4EE, matched with a small tolerance.
BOOL ETTikTokColorMatches(CGFloat r, CGFloat g, CGFloat b) {
    const CGFloat tol = 0.045;
    BOOL pink = fabs(r - 0.9961) < tol && fabs(g - 0.1725) < tol && fabs(b - 0.3333) < tol;
    BOOL cyan = fabs(r - 0.1451) < tol && fabs(g - 0.9569) < tol && fabs(b - 0.9333) < tol;
    return pink || cyan;
}

// MARK: - Choices

NSArray<NSDictionary<NSString *, NSString *> *> *ETFontChoices(void) {
    static NSArray *choices = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        choices = @[
            @{@"title": @"System (SF)", @"regular": @"", @"bold": @""},
            @{@"title": @"Avenir Next", @"regular": @"AvenirNext-Regular", @"bold": @"AvenirNext-DemiBold"},
            @{@"title": @"Futura", @"regular": @"Futura-Medium", @"bold": @"Futura-Bold"},
            @{@"title": @"Helvetica Neue", @"regular": @"HelveticaNeue", @"bold": @"HelveticaNeue-Bold"},
            @{@"title": @"Menlo", @"regular": @"Menlo-Regular", @"bold": @"Menlo-Bold"},
            @{@"title": @"Courier New", @"regular": @"CourierNewPSMT", @"bold": @"CourierNewPS-BoldMT"},
            @{@"title": @"Georgia", @"regular": @"Georgia", @"bold": @"Georgia-Bold"},
            @{@"title": @"Chalkboard SE", @"regular": @"ChalkboardSE-Regular", @"bold": @"ChalkboardSE-Bold"},
            @{@"title": @"Marker Felt", @"regular": @"MarkerFelt-Thin", @"bold": @"MarkerFelt-Wide"},
            @{@"title": @"Noteworthy", @"regular": @"Noteworthy-Light", @"bold": @"Noteworthy-Bold"},
            @{@"title": @"Papyrus", @"regular": @"Papyrus", @"bold": @"Papyrus"},
            @{@"title": @"Party LET", @"regular": @"PartyLetPlain", @"bold": @"PartyLetPlain"},
            @{@"title": @"Snell Roundhand", @"regular": @"SnellRoundhand", @"bold": @"SnellRoundhand-Bold"},
            @{@"title": @"Zapfino", @"regular": @"Zapfino", @"bold": @"Zapfino"},
            @{@"title": @"Gill Sans", @"regular": @"GillSans", @"bold": @"GillSans-Bold"},
            @{@"title": @"Optima", @"regular": @"Optima-Regular", @"bold": @"Optima-Bold"},
            @{@"title": @"Palatino", @"regular": @"Palatino-Roman", @"bold": @"Palatino-Bold"},
            @{@"title": @"Times New Roman", @"regular": @"TimesNewRomanPSMT", @"bold": @"TimesNewRomanPS-BoldMT"},
            @{@"title": @"Trebuchet MS", @"regular": @"TrebuchetMS", @"bold": @"TrebuchetMS-Bold"},
            @{@"title": @"Verdana", @"regular": @"Verdana", @"bold": @"Verdana-Bold"},
            @{@"title": @"American Typewriter", @"regular": @"AmericanTypewriter", @"bold": @"AmericanTypewriter-Bold"},
            @{@"title": @"Arial Rounded MT Bold", @"regular": @"ArialRoundedMTBold", @"bold": @"ArialRoundedMTBold"},
        ];
    });
    return choices;
}

NSString *ETFontPSName(NSString *family, BOOL bold) {
    for (NSDictionary<NSString *, NSString *> *entry in ETFontChoices()) {
        if ([entry[@"title"] isEqualToString:family]) {
            return bold ? entry[@"bold"] : entry[@"regular"];
        }
    }
    return @"";
}

NSArray<NSDictionary<NSString *, NSString *> *> *ETRegionChoices(void) {
    static NSArray *choices = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        choices = @[
            @{@"title": @"United States", @"value": @"US"},
            @{@"title": @"United Kingdom", @"value": @"GB"},
            @{@"title": @"Canada", @"value": @"CA"},
            @{@"title": @"Australia", @"value": @"AU"},
            @{@"title": @"Germany", @"value": @"DE"},
            @{@"title": @"France", @"value": @"FR"},
            @{@"title": @"Spain", @"value": @"ES"},
            @{@"title": @"Italy", @"value": @"IT"},
            @{@"title": @"Netherlands", @"value": @"NL"},
            @{@"title": @"Sweden", @"value": @"SE"},
            @{@"title": @"Poland", @"value": @"PL"},
            @{@"title": @"Turkey", @"value": @"TR"},
            @{@"title": @"Brazil", @"value": @"BR"},
            @{@"title": @"Mexico", @"value": @"MX"},
            @{@"title": @"India", @"value": @"IN"},
            @{@"title": @"Indonesia", @"value": @"ID"},
            @{@"title": @"Philippines", @"value": @"PH"},
            @{@"title": @"Japan", @"value": @"JP"},
            @{@"title": @"South Korea", @"value": @"KR"},
            @{@"title": @"Thailand", @"value": @"TH"},
            @{@"title": @"Vietnam", @"value": @"VN"},
            @{@"title": @"Malaysia", @"value": @"MY"},
            @{@"title": @"Singapore", @"value": @"SG"},
            @{@"title": @"Saudi Arabia", @"value": @"SA"},
            @{@"title": @"United Arab Emirates", @"value": @"AE"},
            @{@"title": @"Russia", @"value": @"RU"},
            @{@"title": @"South Africa", @"value": @"ZA"},
            @{@"title": @"Nigeria", @"value": @"NG"},
            @{@"title": @"Egypt", @"value": @"EG"},
        ];
    });
    return choices;
}

NSArray<NSDictionary<NSString *, NSString *> *> *ETColorPresets(void) {
    static NSArray *presets = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        presets = @[
            @{@"title": @"Emerald", @"hex": @"#52F2A6"},
            @{@"title": @"TikTok Pink", @"hex": @"#FE2C55"},
            @{@"title": @"TikTok Cyan", @"hex": @"#25F4EE"},
            @{@"title": @"Violet", @"hex": @"#A78BFA"},
            @{@"title": @"Amber", @"hex": @"#FFC857"},
            @{@"title": @"Ocean Blue", @"hex": @"#4F8CFF"},
            @{@"title": @"Rose", @"hex": @"#FF6B9A"},
            @{@"title": @"Mint", @"hex": @"#7CF5D0"},
            @{@"title": @"Sunset", @"hex": @"#FF8A4C"},
            @{@"title": @"Slate", @"hex": @"#8FA3B8"},
            @{@"title": @"White", @"hex": @"#FFFFFF"},
            @{@"title": @"Ink", @"hex": @"#0B0F14"},
        ];
    });
    return presets;
}

NSString *ETRegionCode(void) {
    NSString *code = [ETString(kETRegion) uppercaseString];
    if (code.length != 2) return @"US";
    return code;
}

CGFloat ETButtonDiameter(void) {
    double scale = ETDouble(kETButtonScale);
    if (scale < 0.7) scale = 0.7;
    if (scale > 1.6) scale = 1.6;
    return (CGFloat)(52.0 * scale);
}

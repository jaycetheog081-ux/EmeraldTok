//
//  ETCommon.h
//  EmeraldTok — shared preferences, colours, fonts, region tables.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const ETDomain;
extern NSString *const ETChangedNotificationName;

// Preference keys
#define kETEnabled            @"enabled"
#define kETShowButton         @"showButton"
#define kETLockSettings       @"lockSettings"
#define kETKeepAwake          @"keepAwake"
#define kETHapticsOff         @"hapticsOff"
#define kETFontEnabled        @"fontEnabled"
#define kETFontFamily         @"fontFamily"
#define kETFontBold           @"fontBold"
#define kETFontScale          @"fontScale"
#define kETAccentEnabled      @"accentEnabled"
#define kETAccentHex          @"accentHex"
#define kETBrandRemap         @"brandRemap"
#define kETStyle              @"style"
#define kETTabBarEnabled      @"tabBarEnabled"
#define kETTabBarHex          @"tabBarHex"
#define kETTabBarTintHex      @"tabBarTintHex"
#define kETTabBarTranslucent  @"tabBarTranslucent"
#define kETNavBarEnabled      @"navBarEnabled"
#define kETNavBarHex          @"navBarHex"
#define kETNavBarTintHex      @"navBarTintHex"
#define kETHideTab1           @"hideTab1"
#define kETHideTab2           @"hideTab2"
#define kETHideTab3           @"hideTab3"
#define kETHideTab4           @"hideTab4"
#define kETHideTab5           @"hideTab5"
#define kETHideTabBar         @"hideTabBar"
#define kETHideLabelsEnabled  @"hideLabelsEnabled"
#define kETHideTokens         @"hideTokens"
#define kETPlaybackEnabled    @"playbackEnabled"
#define kETPlaybackSpeed      @"playbackSpeed"
#define kETLoopVideo          @"loopVideo"
#define kETMuted              @"muted"
#define kETRegionEnabled      @"regionEnabled"
#define kETRegion             @"region"
#define kETButtonX            @"buttonX"
#define kETButtonY            @"buttonY"
#define kETButtonScale        @"buttonScale"

// Preferences layer
void ETReloadPrefs(void);
void ETResetAllPrefs(void);
id _Nullable ETValue(NSString *key);
BOOL ETBool(NSString *key);
NSInteger ETInteger(NSString *key);
double ETDouble(NSString *key);
NSString *ETString(NSString *key);
void ETSetPref(NSString *key, id _Nullable value);
void ETPostChanged(void);
BOOL ETTweakOn(void);

// Colours
UIColor * _Nullable ETColorFromHex(NSString *hex, UIColor * _Nullable fallback);
BOOL ETHexToRGB(NSString *hex, CGFloat * _Nullable r, CGFloat * _Nullable g, CGFloat * _Nullable b);
NSString *ETNormalizeHex(NSString *hex);
BOOL ETTikTokColorMatches(CGFloat r, CGFloat g, CGFloat b);
UIColor *ETAccentColor(void);

// Fonts / region / choices
NSArray<NSDictionary<NSString *, NSString *> *> *ETFontChoices(void);
NSArray<NSDictionary<NSString *, NSString *> *> *ETRegionChoices(void);
NSArray<NSDictionary<NSString *, NSString *> *> *ETColorPresets(void);
NSString *ETFontPSName(NSString *family, BOOL bold);
NSString *ETRegionCode(void);

// Geometry
CGFloat ETButtonDiameter(void);

#ifdef __cplusplus
}
#endif

NS_ASSUME_NONNULL_END

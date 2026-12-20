//
//  Tweak.xm
//  EmeraldTok — TikTok customisation suite.
//
//  Hooks: fonts, colours, interface style, tab/nav bars, tab filtering,
//  text-based element hiding, AVPlayer speed/loop/mute, haptics, region,
//  keep-awake, and the floating editor entry point.
//

#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreFoundation/CoreFoundation.h>
#import <dispatch/dispatch.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import "ETCommon.h"
#import "ETMenuButton.h"

static char kETTabBarStyleKey;
static char kETNavBarStyleKey;
static char kETTabFilteredKey;
static char kETHiddenByUsKey;
static char kETWindowStyleKey;

#pragma mark - Fonts

static CGFloat ETScaledSize(CGFloat size) {
    if (!(ETTweakOn() && ETBool(kETFontEnabled))) return size;
    double scale = ETDouble(kETFontScale);
    if (scale < 0.5 || scale > 2.0) scale = 1.0;
    return MAX(1.0, size * scale);
}

static UIFont *ETOverrideFont(CGFloat size) {
    if (!(ETTweakOn() && ETBool(kETFontEnabled))) return nil;
    NSString *family = ETString(kETFontFamily);
    NSString *psName = ETFontPSName(family, ETBool(kETFontBold));
    if (psName.length == 0) return nil;
    return [UIFont fontWithName:psName size:size];
}

%hook UIFont
+ (UIFont *)systemFontOfSize:(CGFloat)size {
    CGFloat scaled = ETScaledSize(size);
    UIFont *override = ETOverrideFont(scaled);
    if (override) return override;
    return %orig(scaled);
}
+ (UIFont *)systemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight {
    CGFloat scaled = ETScaledSize(size);
    UIFont *override = ETOverrideFont(scaled);
    if (override) return override;
    return %orig(scaled, weight);
}
+ (UIFont *)boldSystemFontOfSize:(CGFloat)size {
    CGFloat scaled = ETScaledSize(size);
    UIFont *override = ETOverrideFont(scaled);
    if (override) return override;
    return %orig(scaled);
}
+ (UIFont *)italicSystemFontOfSize:(CGFloat)size {
    CGFloat scaled = ETScaledSize(size);
    UIFont *override = ETOverrideFont(scaled);
    if (override) return override;
    return %orig(scaled);
}
+ (UIFont *)monospacedSystemFontOfSize:(CGFloat)size weight:(UIFontWeight)weight {
    CGFloat scaled = ETScaledSize(size);
    UIFont *override = ETOverrideFont(scaled);
    if (override) return override;
    return %orig(scaled, weight);
}
- (UIFont *)fontWithSize:(CGFloat)size {
    CGFloat scaled = ETScaledSize(size);
    UIFont *override = ETOverrideFont(scaled);
    if (override) return override;
    return %orig(scaled);
}
%end

#pragma mark - Colours

static __thread BOOL ETInColorHook = NO;

%hook UIColor
+ (UIColor *)colorWithRed:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha {
    if (!ETInColorHook && ETTweakOn() && ETBool(kETBrandRemap) && ETTikTokColorMatches(red, green, blue)) {
        ETInColorHook = YES;
        UIColor *replacement = ETAccentColor();
        ETInColorHook = NO;
        if (replacement) return replacement;
    }
    return %orig(red, green, blue, alpha);
}
+ (UIColor *)colorWithDisplayP3Red:(CGFloat)red green:(CGFloat)green blue:(CGFloat)blue alpha:(CGFloat)alpha {
    if (!ETInColorHook && ETTweakOn() && ETBool(kETBrandRemap) && ETTikTokColorMatches(red, green, blue)) {
        ETInColorHook = YES;
        UIColor *replacement = ETAccentColor();
        ETInColorHook = NO;
        if (replacement) return replacement;
    }
    return %orig(red, green, blue, alpha);
}
%end

#pragma mark - Windows, style, keep awake

static void ETApplyWindowAppearance(UIWindow *window) {
    if (!window) return;
    BOOL on = ETTweakOn();
    if (on && ETBool(kETAccentEnabled)) {
        UIColor *accent = ETAccentColor();
        if (accent) window.tintColor = accent;
    }
    NSInteger style = on ? ETInteger(kETStyle) : 0;
    if (style == 1 || style == 2) {
        window.overrideUserInterfaceStyle = (style == 1) ? UIUserInterfaceStyleDark : UIUserInterfaceStyleLight;
        objc_setAssociatedObject(window, &kETWindowStyleKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    } else if ([objc_getAssociatedObject(window, &kETWindowStyleKey) boolValue]) {
        window.overrideUserInterfaceStyle = UIUserInterfaceStyleUnspecified;
        objc_setAssociatedObject(window, &kETWindowStyleKey, @NO, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}

static void ETRestoreHiddenViewsInView(UIView *view) {
    if (!view) return;
    if ([objc_getAssociatedObject(view, &kETHiddenByUsKey) boolValue]) {
        objc_setAssociatedObject(view, &kETHiddenByUsKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        view.hidden = NO;
    }
    for (UIView *subview in view.subviews) {
        ETRestoreHiddenViewsInView(subview);
    }
}

static void ETRestoreHiddenViews(void) {
    for (UIWindow *window in [UIApplication sharedApplication].windows) {
        ETRestoreHiddenViewsInView(window);
    }
}

static void ETApplyGlobalAppearance(void) {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ ETApplyGlobalAppearance(); });
        return;
    }
    BOOL on = ETTweakOn();
    for (UIWindow *window in [UIApplication sharedApplication].windows) {
        ETApplyWindowAppearance(window);
    }
    [UIApplication sharedApplication].idleTimerDisabled = (on && ETBool(kETKeepAwake));
    if (!(on && ETBool(kETHideLabelsEnabled))) {
        ETRestoreHiddenViews();
    }
}

%hook UIWindow
- (void)makeKeyAndVisible {
    %orig;
    ETApplyWindowAppearance(self);
}
- (void)didBecomeKeyWindow {
    %orig;
    ETApplyWindowAppearance(self);
}
- (void)motionEnded:(UIEventSubtype)motion withEvent:(UIEvent *)event {
    if (motion == UIEventSubtypeMotionShake && ETTweakOn()) {
        ETShowSettings();
    }
    %orig;
}
%end

%hook UIApplication
- (void)motionEnded:(UIEventSubtype)motion withEvent:(UIEvent *)event {
    if (motion == UIEventSubtypeMotionShake && ETTweakOn()) {
        ETShowSettings();
    }
    %orig;
}
- (void)setIdleTimerDisabled:(BOOL)idleTimerDisabled {
    if (ETTweakOn() && ETBool(kETKeepAwake)) idleTimerDisabled = YES;
    %orig(idleTimerDisabled);
}
%end

#pragma mark - Tab bar and navigation bar styling

static void ETConfigureItemAppearance(UITabBarItemAppearance *item, UIColor *selected, UIColor *normal) {
    if (!item) return;
    item.selected.iconColor = selected;
    item.normal.iconColor = normal;
    NSDictionary *selectedAttrs = @{NSForegroundColorAttributeName: selected};
    NSDictionary *normalAttrs = @{NSForegroundColorAttributeName: normal};
    item.selected.titleTextAttributes = selectedAttrs;
    item.normal.titleTextAttributes = normalAttrs;
}

static void ETApplyTabBarStyle(UITabBar *bar) {
    if (!bar || !(ETTweakOn() && ETBool(kETTabBarEnabled))) return;
    NSString *bgHex = ETString(kETTabBarHex);
    NSString *tintHex = ETString(kETTabBarTintHex);
    BOOL translucent = ETBool(kETTabBarTranslucent);
    NSString *config = [NSString stringWithFormat:@"%@|%@|%d", bgHex, tintHex, translucent ? 1 : 0];
    if ([objc_getAssociatedObject(bar, &kETTabBarStyleKey) isEqual:config]) return;
    objc_setAssociatedObject(bar, &kETTabBarStyleKey, config, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UIColor *bg = ETColorFromHex(bgHex, nil);
    UIColor *tint = ETColorFromHex(tintHex, nil) ?: ETAccentColor();
    if (bg) {
        UITabBarAppearance *appearance = [bar.standardAppearance copy];
        if (!appearance) appearance = [[UITabBarAppearance alloc] init];
        if (translucent) {
            [appearance configureWithDefaultBackground];
            appearance.backgroundColor = [bg colorWithAlphaComponent:0.78];
        } else {
            [appearance configureWithOpaqueBackground];
            appearance.backgroundColor = bg;
        }
        appearance.shadowColor = [bg colorWithAlphaComponent:0.6];
        UIColor *normal = [tint colorWithAlphaComponent:0.55];
        ETConfigureItemAppearance(appearance.stackedLayoutAppearance, tint, normal);
        ETConfigureItemAppearance(appearance.inlineLayoutAppearance, tint, normal);
        ETConfigureItemAppearance(appearance.compactInlineLayoutAppearance, tint, normal);
        bar.standardAppearance = appearance;
        // scrollEdgeAppearance is iOS 15+; send it dynamically so the tweak
        // also builds against the older clang-11 toolchain without the
        // __isOSVersionAtLeast compiler-rt helper.
        SEL scrollEdgeSel = @selector(setScrollEdgeAppearance:);
        if ([bar respondsToSelector:scrollEdgeSel]) {
            ((void (*)(id, SEL, id))objc_msgSend)(bar, scrollEdgeSel, appearance);
        }
        bar.barTintColor = bg;
        bar.backgroundColor = bg;
        bar.translucent = translucent;
    }
    if (tint) bar.tintColor = tint;
}

static void ETApplyNavBarStyle(UINavigationBar *bar) {
    if (!bar || !(ETTweakOn() && ETBool(kETNavBarEnabled))) return;
    NSString *bgHex = ETString(kETNavBarHex);
    NSString *tintHex = ETString(kETNavBarTintHex);
    NSString *config = [NSString stringWithFormat:@"%@|%@", bgHex, tintHex];
    if ([objc_getAssociatedObject(bar, &kETNavBarStyleKey) isEqual:config]) return;
    objc_setAssociatedObject(bar, &kETNavBarStyleKey, config, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    UIColor *bg = ETColorFromHex(bgHex, nil);
    UIColor *tint = ETColorFromHex(tintHex, nil) ?: ETAccentColor();
    UINavigationBarAppearance *appearance = [bar.standardAppearance copy];
    if (!appearance) appearance = [[UINavigationBarAppearance alloc] init];
    [appearance configureWithOpaqueBackground];
    if (bg) {
        appearance.backgroundColor = bg;
        appearance.shadowColor = bg;
    }
    if (tint) {
        NSDictionary *attrs = @{NSForegroundColorAttributeName: tint};
        appearance.titleTextAttributes = attrs;
        appearance.largeTitleTextAttributes = attrs;
        bar.tintColor = tint;
    }
    bar.standardAppearance = appearance;
    bar.scrollEdgeAppearance = appearance;
    if (bg) bar.barTintColor = bg;
}

%hook UITabBar
- (void)layoutSubviews {
    %orig;
    ETApplyTabBarStyle(self);
}
%end

%hook UINavigationBar
- (void)layoutSubviews {
    %orig;
    ETApplyNavBarStyle(self);
}
%end

#pragma mark - Tab filtering

%hook UITabBarController
- (void)setViewControllers:(NSArray *)viewControllers {
    if (ETTweakOn() && viewControllers.count >= 2 && objc_getAssociatedObject(self, &kETTabFilteredKey) == nil) {
        NSString *keys[5] = {kETHideTab1, kETHideTab2, kETHideTab3, kETHideTab4, kETHideTab5};
        NSInteger mask = 0;
        for (int i = 0; i < 5; i++) {
            if (ETBool(keys[i])) mask |= (1 << i);
        }
        if (mask != 0) {
            NSMutableArray *kept = [NSMutableArray arrayWithCapacity:viewControllers.count];
            [viewControllers enumerateObjectsUsingBlock:^(id vc, NSUInteger idx, BOOL *stop) {
                if (idx < 31 && (mask & (1 << idx)) != 0) return;
                [kept addObject:vc];
            }];
            if (kept.count >= 1) viewControllers = kept;
            objc_setAssociatedObject(self, &kETTabFilteredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
    }
    %orig(viewControllers);
}
- (void)viewDidLayoutSubviews {
    %orig;
    if (ETTweakOn() && ETBool(kETHideTabBar)) {
        self.tabBar.hidden = YES;
    }
}
%end

#pragma mark - Text-based element hiding

static BOOL ETShouldHideText(NSString *text) {
    if (!(ETTweakOn() && ETBool(kETHideLabelsEnabled))) return NO;
    if (text.length == 0 || text.length > 80) return NO;
    static NSString *sLastRaw = nil;
    static NSArray<NSString *> *sTokens = nil;
    NSString *raw = ETString(kETHideTokens);
    if (sLastRaw == nil || ![sLastRaw isEqualToString:raw]) {
        sLastRaw = [raw copy];
        NSMutableArray<NSString *> *tokens = [NSMutableArray array];
        for (NSString *piece in [raw componentsSeparatedByString:@","]) {
            NSString *token = [piece stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (token.length > 0) [tokens addObject:token];
        }
        sTokens = [tokens copy];
    }
    for (NSString *token in sTokens) {
        if ([text localizedCaseInsensitiveContainsString:token]) return YES;
    }
    return NO;
}

static void ETApplyTextVisibility(UIView *view, NSString *text) {
    if (!view) return;
    if (ETShouldHideText(text)) {
        view.hidden = YES;
        objc_setAssociatedObject(view, &kETHiddenByUsKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    } else if ([objc_getAssociatedObject(view, &kETHiddenByUsKey) boolValue]) {
        objc_setAssociatedObject(view, &kETHiddenByUsKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        view.hidden = NO;
    }
}

%hook UILabel
- (void)setText:(NSString *)text {
    %orig(text);
    ETApplyTextVisibility(self, text);
}
%end

%hook UIButton
- (void)setTitle:(NSString *)title forState:(UIControlState)state {
    %orig(title, state);
    ETApplyTextVisibility(self, title);
}
%end

#pragma mark - AVPlayer playback

@interface ETPlayerLoopRegistry : NSObject
+ (instancetype)shared;
- (void)registerPlayer:(AVPlayer *)player forItem:(AVPlayerItem *)item;
- (void)itemDidEnd:(NSNotification *)note;
@end

@implementation ETPlayerLoopRegistry {
    NSMapTable<AVPlayerItem *, AVPlayer *> *_map;
}

+ (instancetype)shared {
    static ETPlayerLoopRegistry *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[ETPlayerLoopRegistry alloc] init];
        instance->_map = [NSMapTable weakToStrongObjectsMapTable];
    });
    return instance;
}

- (void)registerPlayer:(AVPlayer *)player forItem:(AVPlayerItem *)item {
    if (!player || !item) return;
    @synchronized (self) {
        [_map setObject:player forKey:item];
    }
}

- (void)itemDidEnd:(NSNotification *)note {
    id object = note.object;
    if (![object isKindOfClass:[AVPlayerItem class]]) return;
    AVPlayer *player = nil;
    @synchronized (self) {
        player = [_map objectForKey:(AVPlayerItem *)object];
    }
    if (!player) return;
    if (!(ETTweakOn() && ETBool(kETLoopVideo))) return;
    __weak AVPlayer *weakPlayer = player;
    [player seekToTime:kCMTimeZero toleranceBefore:kCMTimeZero toleranceAfter:kCMTimeZero completionHandler:^(BOOL finished) {
        if (finished && ETTweakOn() && ETBool(kETLoopVideo)) {
            [weakPlayer play];
        }
    }];
}

@end

%hook AVPlayer
- (void)setRate:(float)rate {
    if (ETTweakOn() && ETBool(kETPlaybackEnabled) && rate > 0.0f) {
        double speed = ETDouble(kETPlaybackSpeed);
        if (speed >= 0.25 && speed <= 4.0) rate = (float)(rate * speed);
    }
    %orig(rate);
}
- (void)setMuted:(BOOL)muted {
    if (ETTweakOn() && ETBool(kETMuted)) muted = YES;
    %orig(muted);
}
- (void)setVolume:(float)volume {
    if (ETTweakOn() && ETBool(kETMuted)) volume = 0.0f;
    %orig(volume);
}
- (void)replaceCurrentItemWithPlayerItem:(AVPlayerItem *)item {
    %orig(item);
    if (ETTweakOn() && ETBool(kETLoopVideo)) {
        [[ETPlayerLoopRegistry shared] registerPlayer:self forItem:item];
    }
}
%end

#pragma mark - Haptics

%hook UIImpactFeedbackGenerator
- (void)impactOccurred {
    if (ETTweakOn() && ETBool(kETHapticsOff)) return;
    %orig;
}
- (void)impactOccurredWithIntensity:(CGFloat)intensity {
    if (ETTweakOn() && ETBool(kETHapticsOff)) return;
    %orig(intensity);
}
%end

%hook UINotificationFeedbackGenerator
- (void)notificationOccurred:(UINotificationFeedbackType)type {
    if (ETTweakOn() && ETBool(kETHapticsOff)) return;
    %orig(type);
}
%end

%hook UISelectionFeedbackGenerator
- (void)selectionChanged {
    if (ETTweakOn() && ETBool(kETHapticsOff)) return;
    %orig;
}
%end

#pragma mark - Region

%hook NSLocale
+ (NSLocale *)currentLocale {
    if (ETTweakOn() && ETBool(kETRegionEnabled)) {
        return [NSLocale localeWithLocaleIdentifier:[NSString stringWithFormat:@"en_%@", ETRegionCode()]];
    }
    return %orig;
}
+ (NSLocale *)autoupdatingCurrentLocale {
    if (ETTweakOn() && ETBool(kETRegionEnabled)) {
        return [NSLocale localeWithLocaleIdentifier:[NSString stringWithFormat:@"en_%@", ETRegionCode()]];
    }
    return %orig;
}
- (NSString *)countryCode {
    if (ETTweakOn() && ETBool(kETRegionEnabled)) return ETRegionCode();
    return %orig;
}
%end

#pragma mark - Bootstrap

static void ETPrefsChangedCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    dispatch_async(dispatch_get_main_queue(), ^{
        ETReloadPrefs();
        ETApplyGlobalAppearance();
        ETMenuButtonRefresh();
    });
}

%ctor {
    @autoreleasepool {
        ETReloadPrefs();
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(),
                                        NULL,
                                        ETPrefsChangedCallback,
                                        (__bridge CFStringRef)ETChangedNotificationName,
                                        NULL,
                                        CFNotificationSuspensionBehaviorDeliverImmediately);
        [[NSNotificationCenter defaultCenter] addObserver:[ETPlayerLoopRegistry shared]
                                                 selector:@selector(itemDidEnd:)
                                                     name:AVPlayerItemDidPlayToEndTimeNotification
                                                   object:nil];
        ETMenuButtonBootstrap();
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.8 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            ETApplyGlobalAppearance();
            ETMenuButtonRefresh();
        });
    }
}

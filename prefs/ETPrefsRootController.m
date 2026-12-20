//
//  ETPrefsRootController.m
//  EmeraldTokPrefs — Settings.app pane (PreferenceLoader bundle).
//

#import <Preferences/Preferences.h>
#import "ETCommon.h"
#import "ETEditor.h"

@interface ETPrefsRootController : PSListController
@end

@implementation ETPrefsRootController

- (NSArray *)specifiers {
    if (!_specifiers) {
        _specifiers = [self et_buildSpecifiers];
    }
    return _specifiers;
}

- (PSSpecifier *)et_switchRow:(NSString *)title key:(NSString *)key defaultValue:(BOOL)defaultValue {
    PSSpecifier *spec = [PSSpecifier preferenceSpecifierNamed:title
                                                        target:self
                                                           set:@selector(setPreferenceValue:specifier:)
                                                           get:@selector(readPreferenceValue:)
                                                        detail:nil
                                                          cell:PSSwitchCell
                                                          edit:nil];
    [spec setProperty:key forKey:@"key"];
    [spec setProperty:ETDomain forKey:@"defaults"];
    [spec setProperty:@(defaultValue) forKey:@"default"];
    return spec;
}

- (NSMutableArray *)et_buildSpecifiers {
    NSMutableArray *specs = [NSMutableArray array];

    [specs addObject:[PSSpecifier groupSpecifierWithName:@"General"]];
    [specs addObject:[self et_switchRow:@"Enable EmeraldTok" key:kETEnabled defaultValue:YES]];
    [specs addObject:[self et_switchRow:@"Floating button" key:kETShowButton defaultValue:YES]];
    [specs addObject:[self et_switchRow:@"Lock settings (Face ID / passcode)" key:kETLockSettings defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Keep screen awake" key:kETKeepAwake defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Disable haptics" key:kETHapticsOff defaultValue:NO]];

    [specs addObject:[PSSpecifier groupSpecifierWithName:@"Fonts & colours"]];
    [specs addObject:[self et_switchRow:@"Override fonts" key:kETFontEnabled defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Bold text" key:kETFontBold defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Accent / tint colour" key:kETAccentEnabled defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Replace TikTok pink & cyan" key:kETBrandRemap defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Custom tab bar" key:kETTabBarEnabled defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Custom navigation bar" key:kETNavBarEnabled defaultValue:NO]];

    [specs addObject:[PSSpecifier groupSpecifierWithName:@"Playback & region"]];
    [specs addObject:[self et_switchRow:@"Playback speed override" key:kETPlaybackEnabled defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Loop videos" key:kETLoopVideo defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Mute audio" key:kETMuted defaultValue:NO]];
    [specs addObject:[self et_switchRow:@"Spoof content region" key:kETRegionEnabled defaultValue:NO]];

    [specs addObject:[PSSpecifier groupSpecifierWithName:@"Editor"]];
    PSSpecifier *button = [PSSpecifier preferenceSpecifierNamed:@"Open full EmeraldTok editor"
                                                         target:self
                                                            set:nil
                                                            get:nil
                                                         detail:nil
                                                           cell:PSButtonCell
                                                           edit:nil];
    [button setProperty:@"openEditor" forKey:@"action"];
    [specs addObject:button];

    PSSpecifier *footer = [PSSpecifier groupSpecifierWithName:@""];
    [footer setProperty:@"Everything — font family and scale, accent and brand colours, interface style, tab and navigation bar styling, tab hiding, text filters, playback speed, region, button size — is also available from the in-app panel: tap the floating Emerald button inside TikTok, or shake the device." forKey:@"footerText"];
    [specs addObject:footer];

    return specs;
}

- (id)readPreferenceValue:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (key.length == 0) return @NO;
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:ETDomain];
    id value = [defaults objectForKey:key];
    if (value != nil) return value;
    id fallback = [specifier propertyForKey:@"default"];
    return fallback ?: @NO;
}

- (void)setPreferenceValue:(id)value specifier:(PSSpecifier *)specifier {
    NSString *key = [specifier propertyForKey:@"key"];
    if (key.length == 0) return;
    NSUserDefaults *defaults = [[NSUserDefaults alloc] initWithSuiteName:ETDomain];
    [defaults setObject:value forKey:key];
    [defaults synchronize];
    ETReloadPrefs();
    ETPostChanged();
}

- (void)openEditor {
    [self et_presentEditor];
}

- (void)openEditor:(id)sender {
    [self et_presentEditor];
}

- (void)et_presentEditor {
    ETSettingsViewController *editor = [[ETSettingsViewController alloc] init];
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:editor];
    [self presentViewController:nav animated:YES completion:nil];
}

@end

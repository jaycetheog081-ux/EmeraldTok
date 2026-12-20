//
//  ETEditor.m
//  EmeraldTok — full in-app settings editor, pickers.
//

#import "ETEditor.h"
#import "ETCommon.h"
#import <stdlib.h>
#import <objc/runtime.h>

static UIColor *ETEditorBackground(void) {
    return [UIColor colorWithRed:0.027 green:0.106 blue:0.094 alpha:1.0];
}
static UIColor *ETEditorCard(void) {
    return [UIColor colorWithRed:0.047 green:0.153 blue:0.133 alpha:1.0];
}
static UIColor *ETEditorText(void) {
    return [UIColor colorWithRed:0.914 green:1.0 blue:0.965 alpha:1.0];
}
static UIColor *ETEditorSecondary(void) {
    return [UIColor colorWithRed:0.576 green:0.741 blue:0.690 alpha:1.0];
}

typedef NS_ENUM(NSInteger, ETRowType) {
    ETRowSwitch,
    ETRowSlider,
    ETRowDisclosure,
    ETRowTextField,
    ETRowAction,
    ETRowSegmented,
    ETRowInfo,
};

@interface ETRow : NSObject
@property (nonatomic) ETRowType type;
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *key;
@property (nonatomic, copy) NSString *action;
@property (nonatomic, copy) NSString *picker;
@property (nonatomic, copy) NSString *placeholder;
@property (nonatomic, copy) NSString *valueText;
@property (nonatomic) double minValue;
@property (nonatomic) double maxValue;
@property (nonatomic, copy) NSArray<NSString *> *options;
@end
@implementation ETRow
@end

@interface ETSection : NSObject
@property (nonatomic, copy) NSString *title;
@property (nonatomic, copy) NSString *footer;
@property (nonatomic, strong) NSArray<ETRow *> *rows;
@end
@implementation ETSection
@end

static ETRow *ETMakeRow(ETRowType type, NSString *title, NSString *key) {
    ETRow *row = [ETRow new];
    row.type = type;
    row.title = title;
    row.key = key;
    row.picker = @"";
    row.action = @"";
    row.placeholder = @"";
    row.valueText = @"";
    row.options = @[];
    return row;
}

static ETRow *ETSwitchRow(NSString *title, NSString *key) {
    return ETMakeRow(ETRowSwitch, title, key);
}
static ETRow *ETSliderRow(NSString *title, NSString *key, double minValue, double maxValue) {
    ETRow *row = ETMakeRow(ETRowSlider, title, key);
    row.minValue = minValue;
    row.maxValue = maxValue;
    return row;
}
static ETRow *ETDisclosureRow(NSString *title, NSString *key, NSString *picker) {
    ETRow *row = ETMakeRow(ETRowDisclosure, title, key);
    row.picker = picker;
    return row;
}
static ETRow *ETTextFieldRow(NSString *title, NSString *key, NSString *placeholder) {
    ETRow *row = ETMakeRow(ETRowTextField, title, key);
    row.placeholder = placeholder;
    return row;
}
static ETRow *ETActionRow(NSString *title, NSString *action) {
    ETRow *row = ETMakeRow(ETRowAction, title, @"");
    row.action = action;
    return row;
}
static ETRow *ETSegmentedRow(NSString *title, NSString *key, NSArray<NSString *> *options) {
    ETRow *row = ETMakeRow(ETRowSegmented, title, key);
    row.options = options;
    return row;
}
static ETRow *ETInfoRow(NSString *title, NSString *value) {
    ETRow *row = ETMakeRow(ETRowInfo, title, @"");
    row.valueText = value;
    return row;
}

static ETSection *ETMakeSection(NSString *title, NSString *footer, NSArray<ETRow *> *rows) {
    ETSection *section = [ETSection new];
    section.title = title;
    section.footer = footer;
    section.rows = rows;
    return section;
}

static char kETRowKeyAssoc;
static char kETValueLabelAssoc;

#pragma mark - ETSettingsViewController

@interface ETSettingsViewController ()
@property (nonatomic, copy) NSArray<ETSection *> *sections;
@end

@implementation ETSettingsViewController

- (instancetype)init {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"EmeraldTok";
    self.tableView.backgroundColor = ETEditorBackground();
    self.tableView.separatorColor = [[UIColor colorWithRed:0.118 green:0.353 blue:0.298 alpha:1.0] colorWithAlphaComponent:0.6];
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemDone target:self action:@selector(doneTapped)];
    self.sections = [self buildSections];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self applyTint];
    [self.tableView reloadData];
}

- (void)applyTint {
    UIColor *accent = ETAccentColor();
    self.navigationController.navigationBar.tintColor = accent;
    self.tableView.tintColor = accent;
}

- (void)doneTapped {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (NSArray<ETSection *> *)buildSections {
    BOOL inSettingsApp = [[[NSBundle mainBundle] bundleIdentifier] isEqualToString:@"com.apple.Preferences"];
    NSMutableArray<ETSection *> *sections = [NSMutableArray array];

    [sections addObject:ETMakeSection(@"General", @"Master switch, floating button, lock, screen and haptics.", @[
        ETSwitchRow(@"Enable EmeraldTok", kETEnabled),
        ETSwitchRow(@"Floating button", kETShowButton),
        ETSwitchRow(@"Lock settings (Face ID / passcode)", kETLockSettings),
        ETSwitchRow(@"Keep screen awake", kETKeepAwake),
        ETSwitchRow(@"Disable haptics", kETHapticsOff),
    ])];

    [sections addObject:ETMakeSection(@"Fonts", @"Override UIKit fonts app-wide. Families come from the built-in iOS font catalogue; bold swaps to the family's bold face when one exists; the scale multiplies every point size. Restart TikTok to apply to existing screens.", @[
        ETSwitchRow(@"Override fonts", kETFontEnabled),
        ETDisclosureRow(@"Font family", kETFontFamily, @"font"),
        ETSwitchRow(@"Bold text", kETFontBold),
        ETSliderRow(@"Text size scale", kETFontScale, 0.80, 1.30),
    ])];

    [sections addObject:ETMakeSection(@"Colours & Theme", @"Accent sets tints on windows, switches, sliders and the Emerald panel. Brand remap swaps TikTok's #FE2C55 pink and #25F4EE cyan for the accent wherever they are built with UIColor RGB initialisers. Interface style overrides every window's trait style.", @[
        ETSwitchRow(@"Accent / tint colour", kETAccentEnabled),
        ETDisclosureRow(@"Accent colour", kETAccentHex, @"color"),
        ETSwitchRow(@"Replace TikTok pink & cyan", kETBrandRemap),
        ETSegmentedRow(@"Interface style", kETStyle, @[@"System", @"Dark", @"Light"]),
        ETSwitchRow(@"Custom tab bar", kETTabBarEnabled),
        ETDisclosureRow(@"Tab bar background", kETTabBarHex, @"color"),
        ETDisclosureRow(@"Tab bar tint", kETTabBarTintHex, @"color"),
        ETSwitchRow(@"Translucent tab bar", kETTabBarTranslucent),
        ETSwitchRow(@"Custom navigation bar", kETNavBarEnabled),
        ETDisclosureRow(@"Navigation bar background", kETNavBarHex, @"color"),
        ETDisclosureRow(@"Navigation bar tint", kETNavBarTintHex, @"color"),
    ])];

    [sections addObject:ETMakeSection(@"Tabs", @"Tabs are hidden by position in the tab bar controller's view controller list — 1 is the first tab. Order varies by TikTok version and region. Restart TikTok after changing.", @[
        ETSwitchRow(@"Hide tab 1", kETHideTab1),
        ETSwitchRow(@"Hide tab 2", kETHideTab2),
        ETSwitchRow(@"Hide tab 3", kETHideTab3),
        ETSwitchRow(@"Hide tab 4", kETHideTab4),
        ETSwitchRow(@"Hide tab 5", kETHideTab5),
        ETSwitchRow(@"Hide the whole tab bar", kETHideTabBar),
    ])];

    [sections addObject:ETMakeSection(@"Filters", @"Text tokens are matched case-insensitively against every UILabel and UIButton title. A matching label or button is hidden immediately; non-matching text restores it. Tokens default to Sponsored and Promoted — add Shop, LIVE, Upgrade and more.", @[
        ETSwitchRow(@"Hide labels / buttons by text", kETHideLabelsEnabled),
        ETTextFieldRow(@"Text tokens", kETHideTokens, @"Sponsored, Promoted, Shop, LIVE"),
    ])];

    [sections addObject:ETMakeSection(@"Playback", @"Speed multiplies AVPlayer rates while playing (0.5×–2.5×). Loop seeks back to the start when an item finishes. Mute forces player volume to zero.", @[
        ETSwitchRow(@"Playback speed override", kETPlaybackEnabled),
        ETSliderRow(@"Speed", kETPlaybackSpeed, 0.50, 2.50),
        ETSwitchRow(@"Loop videos", kETLoopVideo),
        ETSwitchRow(@"Mute audio", kETMuted),
    ])];

    [sections addObject:ETMakeSection(@"Region", @"Region spoofing hooks NSLocale.currentLocale, autoupdatingCurrentLocale and countryCode inside TikTok so the app resolves its storefront to the selected country. Restart TikTok after changing.", @[
        ETSwitchRow(@"Spoof content region", kETRegionEnabled),
        ETDisclosureRow(@"Region", kETRegion, @"region"),
    ])];

    [sections addObject:ETMakeSection(@"Floating button", @"Drag the Emerald button anywhere on screen. Tap it to open this editor; shake the device as a second way in. Size scales the button without affecting TikTok's UI.", @[
        ETSliderRow(@"Button size", kETButtonScale, 0.80, 1.40),
        ETInfoRow(@"Version", @"1.0.0"),
    ])];

    NSMutableArray<ETRow *> *actions = [NSMutableArray array];
    [actions addObject:ETActionRow(@"Reset all EmeraldTok settings", @"resetAction")];
    if (!inSettingsApp) {
        [actions addObject:ETActionRow(@"Restart TikTok", @"restartAction")];
    }
    [sections addObject:ETMakeSection(@"Actions", inSettingsApp ? @"Restart TikTok from the in-app panel or from the Home Screen after changing settings." : @"Restarting quits TikTok so every setting (fonts, tabs, region) is applied on next launch.", actions)];

    return sections;
}

#pragma mark Table data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return (NSInteger)self.sections.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)self.sections[section].rows.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sections[section].title;
}

- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return self.sections[section].footer;
}

- (void)tableView:(UITableView *)tableView willDisplayHeaderView:(UIView *)view forSection:(NSInteger)section {
    if ([view isKindOfClass:[UITableViewHeaderFooterView class]]) {
        UITableViewHeaderFooterView *header = (UITableViewHeaderFooterView *)view;
        header.textLabel.textColor = ETAccentColor();
        header.textLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightBold];
    }
}

- (void)tableView:(UITableView *)tableView willDisplayFooterView:(UIView *)view forSection:(NSInteger)section {
    if ([view isKindOfClass:[UITableViewHeaderFooterView class]]) {
        UITableViewHeaderFooterView *footer = (UITableViewHeaderFooterView *)view;
        footer.textLabel.textColor = ETEditorSecondary();
        footer.textLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    }
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ETRow *row = self.sections[indexPath.section].rows[indexPath.row];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    cell.backgroundColor = ETEditorCard();
    cell.contentView.backgroundColor = ETEditorCard();
    cell.textLabel.textColor = ETEditorText();
    cell.textLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    cell.detailTextLabel.textColor = ETEditorSecondary();
    cell.detailTextLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];

    switch (row.type) {
        case ETRowSwitch: {
            cell.textLabel.text = row.title;
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UISwitch *toggle = [[UISwitch alloc] init];
            toggle.onTintColor = ETAccentColor();
            toggle.on = ETBool(row.key);
            objc_setAssociatedObject(toggle, &kETRowKeyAssoc, row.key, OBJC_ASSOCIATION_COPY_NONATOMIC);
            [toggle addTarget:self action:@selector(switchChanged:) forControlEvents:UIControlEventValueChanged];
            cell.accessoryView = toggle;
            break;
        }
        case ETRowSlider: {
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UILabel *titleLabel = [[UILabel alloc] init];
            titleLabel.text = row.title;
            titleLabel.textColor = ETEditorText();
            titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
            [titleLabel setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
            UILabel *valueLabel = [[UILabel alloc] init];
            valueLabel.textColor = ETAccentColor();
            valueLabel.font = [UIFont monospacedDigitSystemFontOfSize:13 weight:UIFontWeightSemibold];
            valueLabel.textAlignment = NSTextAlignmentRight;
            valueLabel.text = [NSString stringWithFormat:@"%.2f×", ETDouble(row.key)];
            [valueLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
            UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, valueLabel]];
            top.axis = UILayoutConstraintAxisHorizontal;
            top.spacing = 8;
            top.alignment = UIStackViewAlignmentCenter;
            UISlider *slider = [[UISlider alloc] init];
            slider.minimumValue = (float)row.minValue;
            slider.maximumValue = (float)row.maxValue;
            slider.value = (float)ETDouble(row.key);
            slider.minimumTrackTintColor = ETAccentColor();
            objc_setAssociatedObject(slider, &kETRowKeyAssoc, row.key, OBJC_ASSOCIATION_COPY_NONATOMIC);
            objc_setAssociatedObject(slider, &kETValueLabelAssoc, valueLabel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            [slider addTarget:self action:@selector(sliderChanged:) forControlEvents:UIControlEventValueChanged];
            [slider addTarget:self action:@selector(sliderCommitted:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
            UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[top, slider]];
            stack.axis = UILayoutConstraintAxisVertical;
            stack.spacing = 6;
            stack.translatesAutoresizingMaskIntoConstraints = NO;
            [cell.contentView addSubview:stack];
            [NSLayoutConstraint activateConstraints:@[
                [stack.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
                [stack.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
                [stack.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:10],
                [stack.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10],
            ]];
            break;
        }
        case ETRowDisclosure: {
            cell.textLabel.text = row.title;
            NSString *value = ETString(row.key);
            cell.detailTextLabel.text = [row.picker isEqualToString:@"color"] ? [value uppercaseString] : value;
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
            break;
        }
        case ETRowTextField: {
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UILabel *titleLabel = [[UILabel alloc] init];
            titleLabel.text = row.title;
            titleLabel.textColor = ETEditorText();
            titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
            [titleLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
            [titleLabel setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
            UITextField *field = [[UITextField alloc] init];
            field.text = ETString(row.key);
            field.textColor = ETEditorText();
            field.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
            field.returnKeyType = UIReturnKeyDone;
            field.autocapitalizationType = UITextAutocapitalizationTypeNone;
            field.autocorrectionType = UITextAutocorrectionTypeNo;
            field.clearButtonMode = UITextFieldViewModeWhileEditing;
            field.textAlignment = NSTextAlignmentRight;
            if (row.placeholder.length) {
                field.attributedPlaceholder = [[NSAttributedString alloc] initWithString:row.placeholder attributes:@{NSForegroundColorAttributeName: [ETEditorSecondary() colorWithAlphaComponent:0.55]}];
            }
            objc_setAssociatedObject(field, &kETRowKeyAssoc, row.key, OBJC_ASSOCIATION_COPY_NONATOMIC);
            [field addTarget:self action:@selector(textFieldChanged:) forControlEvents:UIControlEventEditingDidEnd | UIControlEventEditingDidEndOnExit];
            UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, field]];
            stack.axis = UILayoutConstraintAxisHorizontal;
            stack.spacing = 12;
            stack.alignment = UIStackViewAlignmentCenter;
            stack.translatesAutoresizingMaskIntoConstraints = NO;
            [cell.contentView addSubview:stack];
            [NSLayoutConstraint activateConstraints:@[
                [stack.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
                [stack.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
                [stack.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:10],
                [stack.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10],
            ]];
            break;
        }
        case ETRowAction: {
            cell.textLabel.text = row.title;
            cell.textLabel.textColor = ETAccentColor();
            break;
        }
        case ETRowSegmented: {
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            UILabel *titleLabel = [[UILabel alloc] init];
            titleLabel.text = row.title;
            titleLabel.textColor = ETEditorText();
            titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
            UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:row.options];
            NSInteger index = ETInteger(row.key);
            if (index < 0 || index >= (NSInteger)row.options.count) index = 0;
            seg.selectedSegmentIndex = index;
            if (@available(iOS 13.0, *)) {
                seg.selectedSegmentTintColor = ETAccentColor();
            }
            seg.backgroundColor = [ETEditorBackground() colorWithAlphaComponent:0.6];
            objc_setAssociatedObject(seg, &kETRowKeyAssoc, row.key, OBJC_ASSOCIATION_COPY_NONATOMIC);
            [seg addTarget:self action:@selector(segmentChanged:) forControlEvents:UIControlEventValueChanged];
            UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[titleLabel, seg]];
            stack.axis = UILayoutConstraintAxisVertical;
            stack.spacing = 8;
            stack.translatesAutoresizingMaskIntoConstraints = NO;
            [cell.contentView addSubview:stack];
            [NSLayoutConstraint activateConstraints:@[
                [stack.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
                [stack.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
                [stack.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:10],
                [stack.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10],
            ]];
            break;
        }
        case ETRowInfo: {
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.textLabel.text = row.title;
            cell.detailTextLabel.text = row.valueText;
            break;
        }
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    ETRow *row = self.sections[indexPath.section].rows[indexPath.row];
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (row.type == ETRowDisclosure) {
        UIViewController *vc = nil;
        if ([row.picker isEqualToString:@"font"]) {
            NSMutableArray<NSDictionary<NSString *, NSString *> *> *items = [NSMutableArray array];
            for (NSDictionary<NSString *, NSString *> *choice in ETFontChoices()) {
                [items addObject:@{@"title": choice[@"title"], @"value": choice[@"title"], @"font": choice[@"title"]}];
            }
            vc = [[ETPickerViewController alloc] initWithTitle:row.title items:items key:row.key];
        } else if ([row.picker isEqualToString:@"region"]) {
            vc = [[ETPickerViewController alloc] initWithTitle:row.title items:ETRegionChoices() key:row.key];
        } else if ([row.picker isEqualToString:@"color"]) {
            vc = [[ETColorPickerViewController alloc] initWithTitle:row.title key:row.key];
        }
        if (vc) [self.navigationController pushViewController:vc animated:YES];
        return;
    }
    if (row.type == ETRowAction) {
        if ([row.action isEqualToString:@"resetAction"]) [self resetAction];
        else if ([row.action isEqualToString:@"restartAction"]) [self restartAction];
    }
}

#pragma mark Control handlers

- (void)switchChanged:(UISwitch *)sender {
    NSString *key = objc_getAssociatedObject(sender, &kETRowKeyAssoc);
    if (!key) return;
    ETSetPref(key, @(sender.isOn));
    [self applyTint];
}

- (void)sliderChanged:(UISlider *)sender {
    UILabel *valueLabel = objc_getAssociatedObject(sender, &kETValueLabelAssoc);
    double value = round((double)sender.value * 100.0) / 100.0;
    valueLabel.text = [NSString stringWithFormat:@"%.2f×", value];
}

- (void)sliderCommitted:(UISlider *)sender {
    NSString *key = objc_getAssociatedObject(sender, &kETRowKeyAssoc);
    if (!key) return;
    double value = round((double)sender.value * 100.0) / 100.0;
    ETSetPref(key, @(value));
    [self applyTint];
}

- (void)segmentChanged:(UISegmentedControl *)sender {
    NSString *key = objc_getAssociatedObject(sender, &kETRowKeyAssoc);
    if (key) ETSetPref(key, @(sender.selectedSegmentIndex));
}

- (void)textFieldChanged:(UITextField *)sender {
    NSString *key = objc_getAssociatedObject(sender, &kETRowKeyAssoc);
    if (!key) return;
    NSString *value = [sender.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
    ETSetPref(key, value);
}

#pragma mark Actions

- (void)resetAction {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Reset EmeraldTok?"
                                                                   message:@"Every EmeraldTok preference returns to its default. Restart TikTok to apply."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Reset" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        ETResetAllPrefs();
        [self applyTint];
        [self.tableView reloadData];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)restartAction {
    NSString *bundleID = [[NSBundle mainBundle] bundleIdentifier] ?: @"";
    if ([bundleID isEqualToString:@"com.apple.Preferences"]) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Restart TikTok"
                                                                       message:@"Close and reopen TikTok from the Home Screen. Restart is available from the in-app EmeraldTok panel."
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Restart TikTok?"
                                                                   message:@"TikTok will quit. Open it again from the Home Screen to apply every change."
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Restart" style:UIAlertActionStyleDestructive handler:^(UIAlertAction *action) {
        exit(0);
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end

#pragma mark - ETPickerViewController

@interface ETPickerViewController ()
@property (nonatomic, copy) NSString *pickerTitle;
@property (nonatomic, copy) NSArray<NSDictionary<NSString *, NSString *> *> *items;
@property (nonatomic, copy) NSString *key;
@end

@implementation ETPickerViewController

- (instancetype)initWithTitle:(NSString *)title items:(NSArray<NSDictionary<NSString *, NSString *> *> *)items key:(NSString *)key {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) {
        _pickerTitle = [title copy];
        _items = [items copy];
        _key = [key copy];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.pickerTitle;
    self.tableView.backgroundColor = ETEditorBackground();
    self.tableView.separatorColor = [[UIColor colorWithRed:0.118 green:0.353 blue:0.298 alpha:1.0] colorWithAlphaComponent:0.6];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.navigationController.navigationBar.tintColor = ETAccentColor();
    self.tableView.tintColor = ETAccentColor();
    [self.tableView reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 1; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return (NSInteger)self.items.count; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary<NSString *, NSString *> *item = self.items[indexPath.row];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.backgroundColor = ETEditorCard();
    cell.contentView.backgroundColor = ETEditorCard();
    cell.textLabel.textColor = ETEditorText();
    cell.textLabel.text = item[@"title"];
    cell.textLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    cell.detailTextLabel.textColor = ETEditorSecondary();

    if (item[@"font"] != nil) {
        UIFont *preview = nil;
        if (![item[@"font"] isEqualToString:@"System (SF)"]) {
            preview = [UIFont fontWithName:ETFontPSName(item[@"font"], NO) size:17];
        }
        if (!preview) preview = [UIFont systemFontOfSize:17];
        cell.textLabel.font = preview;
        cell.detailTextLabel.text = @"The quick brown fox · 0123456789";
        cell.detailTextLabel.font = [UIFont systemFontOfSize:12];
    }

    NSString *current = ETString(self.key);
    NSString *value = item[@"value"] ?: item[@"title"];
    cell.accessoryType = [value isEqualToString:current] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSDictionary<NSString *, NSString *> *item = self.items[indexPath.row];
    NSString *value = item[@"value"] ?: item[@"title"];
    ETSetPref(self.key, value);
    [self.navigationController popViewControllerAnimated:YES];
}

@end

#pragma mark - ETColorPickerViewController

@interface ETColorPickerViewController ()
@property (nonatomic, copy) NSString *pickerTitle;
@property (nonatomic, copy) NSString *colorKey;
@property (nonatomic, copy) NSArray<NSDictionary<NSString *, NSString *> *> *presets;
@property (nonatomic, strong) UITextField *hexField;
@end

@implementation ETColorPickerViewController

- (instancetype)initWithTitle:(NSString *)title key:(NSString *)key {
    self = [super initWithStyle:UITableViewStyleInsetGrouped];
    if (self) {
        _pickerTitle = [title copy];
        _colorKey = [key copy];
        _presets = ETColorPresets();
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.pickerTitle;
    self.tableView.backgroundColor = ETEditorBackground();
    self.tableView.separatorColor = [[UIColor colorWithRed:0.118 green:0.353 blue:0.298 alpha:1.0] colorWithAlphaComponent:0.6];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.navigationController.navigationBar.tintColor = ETAccentColor();
    self.tableView.tintColor = ETAccentColor();
    [self.tableView reloadData];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return section == 0 ? 1 : (NSInteger)self.presets.count;
}
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return section == 0 ? @"Custom hex" : @"Presets";
}
- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    return section == 0 ? @"Accepts #RRGGBB, RRGGBB or #RGB. The colour is stored uppercase." : @"Tap a preset to select it and return.";
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
    cell.backgroundColor = ETEditorCard();
    cell.contentView.backgroundColor = ETEditorCard();
    cell.textLabel.textColor = ETEditorText();
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    if (indexPath.section == 0) {
        UITextField *field = [[UITextField alloc] init];
        field.text = ETString(self.colorKey);
        field.placeholder = @"#52F2A6";
        field.textColor = ETEditorText();
        field.font = [UIFont monospacedSystemFontOfSize:16 weight:UIFontWeightSemibold];
        field.autocapitalizationType = UITextAutocapitalizationTypeAllCharacters;
        field.autocorrectionType = UITextAutocorrectionTypeNo;
        field.returnKeyType = UIReturnKeyDone;
        field.clearButtonMode = UITextFieldViewModeWhileEditing;
        field.translatesAutoresizingMaskIntoConstraints = NO;
        [field addTarget:self action:@selector(hexEditing:) forControlEvents:UIControlEventEditingChanged];
        [field addTarget:self action:@selector(hexCommitted:) forControlEvents:UIControlEventEditingDidEnd | UIControlEventEditingDidEndOnExit];
        self.hexField = field;
        [cell.contentView addSubview:field];
        [NSLayoutConstraint activateConstraints:@[
            [field.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
            [field.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
            [field.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:6],
            [field.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-6],
            [field.heightAnchor constraintGreaterThanOrEqualToConstant:38],
        ]];
        return cell;
    }

    NSDictionary<NSString *, NSString *> *preset = self.presets[indexPath.row];
    NSString *hex = preset[@"hex"];
    UIView *swatch = [[UIView alloc] init];
    swatch.translatesAutoresizingMaskIntoConstraints = NO;
    swatch.backgroundColor = ETColorFromHex(hex, [UIColor grayColor]);
    swatch.layer.cornerRadius = 11;
    swatch.layer.borderWidth = 1.0;
    swatch.layer.borderColor = [[UIColor whiteColor] colorWithAlphaComponent:0.25].CGColor;
    [swatch.widthAnchor constraintEqualToConstant:22].active = YES;
    [swatch.heightAnchor constraintEqualToConstant:22].active = YES;

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = preset[@"title"];
    titleLabel.textColor = ETEditorText();
    titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    UILabel *hexLabel = [[UILabel alloc] init];
    hexLabel.text = [hex uppercaseString];
    hexLabel.textColor = ETEditorSecondary();
    hexLabel.font = [UIFont monospacedSystemFontOfSize:12 weight:UIFontWeightRegular];
    hexLabel.textAlignment = NSTextAlignmentRight;
    [hexLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];

    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[swatch, titleLabel, hexLabel]];
    stack.axis = UILayoutConstraintAxisHorizontal;
    stack.spacing = 12;
    stack.alignment = UIStackViewAlignmentCenter;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [cell.contentView addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:16],
        [stack.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-16],
        [stack.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:10],
        [stack.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10],
    ]];

    NSString *current = [ETNormalizeHex(ETString(self.colorKey)) uppercaseString];
    cell.accessoryType = [current isEqualToString:[hex uppercaseString]] ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) return;
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSString *hex = self.presets[indexPath.row][@"hex"];
    ETSetPref(self.colorKey, [hex uppercaseString]);
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)hexEditing:(UITextField *)field {
    CGFloat r = 0, g = 0, b = 0;
    BOOL valid = ETHexToRGB(field.text, &r, &g, &b);
    field.textColor = valid ? ETEditorText() : [UIColor systemRedColor];
}

- (void)hexCommitted:(UITextField *)field {
    NSString *normalized = ETNormalizeHex(field.text);
    CGFloat r = 0, g = 0, b = 0;
    if (!ETHexToRGB(normalized, &r, &g, &b)) {
        field.textColor = [UIColor systemRedColor];
        return;
    }
    field.text = [normalized uppercaseString];
    field.textColor = ETEditorText();
    ETSetPref(self.colorKey, [normalized uppercaseString]);
    [self.tableView reloadData];
}

@end

//
//  ETMenuButton.m
//  EmeraldTok — floating button window and settings presentation.
//

#import "ETMenuButton.h"
#import "ETCommon.h"
#import "ETEditor.h"
#import <LocalAuthentication/LocalAuthentication.h>
#import <dispatch/dispatch.h>
#import <QuartzCore/QuartzCore.h>

static UIWindow *gButtonWindow = nil;
static UIButton *gButton = nil;
static BOOL gDragging = NO;
static NSTimeInterval gLastPresent = 0.0;

@interface ETMenuButtonHandler : NSObject
+ (instancetype)shared;
- (void)buttonTapped;
- (void)buttonPanned:(UIPanGestureRecognizer *)recognizer;
@end

@implementation ETMenuButtonHandler

+ (instancetype)shared {
    static ETMenuButtonHandler *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[ETMenuButtonHandler alloc] init];
    });
    return instance;
}

- (void)buttonTapped {
    ETShowSettings();
}

- (void)buttonPanned:(UIPanGestureRecognizer *)recognizer {
    if (!gButtonWindow) return;
    UIScreen *screen = gButtonWindow.screen ?: [UIScreen mainScreen];
    CGRect bounds = screen.bounds;
    CGPoint translation = [recognizer translationInView:gButtonWindow];
    CGPoint center = gButtonWindow.center;
    center.x += translation.x;
    center.y += translation.y;
    [recognizer setTranslation:CGPointZero inView:gButtonWindow];

    CGFloat dx = gButtonWindow.bounds.size.width / 2.0;
    CGFloat dy = gButtonWindow.bounds.size.height / 2.0;
    center.x = MAX(dx + 4.0, MIN(bounds.size.width - dx - 4.0, center.x));
    center.y = MAX(dy + 4.0, MIN(bounds.size.height - dy - 4.0, center.y));
    gButtonWindow.center = center;

    if (recognizer.state == UIGestureRecognizerStateBegan) {
        gDragging = YES;
        gButton.alpha = 0.78;
    } else if (recognizer.state == UIGestureRecognizerStateEnded || recognizer.state == UIGestureRecognizerStateCancelled || recognizer.state == UIGestureRecognizerStateFailed) {
        gDragging = NO;
        gButton.alpha = 1.0;
        if (bounds.size.width > 0 && bounds.size.height > 0) {
            ETSetPref(kETButtonX, @(center.x / bounds.size.width));
            ETSetPref(kETButtonY, @(center.y / bounds.size.height));
        }
    }
}

@end

static UIWindowScene *ETActiveWindowScene(void) {
    UIWindowScene *inactive = nil;
    for (UIScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) continue;
        if (scene.activationState == UISceneActivationStateForegroundActive) return (UIWindowScene *)scene;
        if (scene.activationState == UISceneActivationStateForegroundInactive && inactive == nil) inactive = (UIWindowScene *)scene;
    }
    return inactive;
}

static UIViewController *ETTopViewController(void) {
    UIViewController *top = nil;
    for (UIWindow *window in [UIApplication sharedApplication].windows) {
        if (window == gButtonWindow) continue;
        if (window.isKeyWindow && window.rootViewController) {
            top = window.rootViewController;
            break;
        }
    }
    if (top == nil) {
        for (UIWindow *window in [UIApplication sharedApplication].windows) {
            if (window == gButtonWindow) continue;
            if (window.rootViewController) {
                top = window.rootViewController;
                break;
            }
        }
    }
    BOOL changed = YES;
    int guard = 0;
    while (top != nil && changed && guard++ < 20) {
        changed = NO;
        if (top.presentedViewController) {
            top = top.presentedViewController;
            changed = YES;
        } else if ([top isKindOfClass:[UINavigationController class]]) {
            UIViewController *visible = ((UINavigationController *)top).visibleViewController;
            if (visible && visible != top) {
                top = visible;
                changed = YES;
            }
        } else if ([top isKindOfClass:[UITabBarController class]]) {
            UIViewController *selected = ((UITabBarController *)top).selectedViewController;
            if (selected && selected != top) {
                top = selected;
                changed = YES;
            }
        }
    }
    return top;
}

static BOOL ETIsEditorVisible(void) {
    UIViewController *top = ETTopViewController();
    UIViewController *presented = top.presentedViewController;
    if (presented == nil) return NO;
    if ([presented isKindOfClass:[ETSettingsViewController class]]) return YES;
    if ([presented isKindOfClass:[UINavigationController class]]) {
        UIViewController *root = ((UINavigationController *)presented).viewControllers.firstObject;
        if ([root isKindOfClass:[ETSettingsViewController class]]) return YES;
    }
    return NO;
}

void ETShowSettings(void) {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ ETShowSettings(); });
        return;
    }
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    if (now - gLastPresent < 0.7) return;
    gLastPresent = now;
    if (ETIsEditorVisible()) return;

    void (^presentBlock)(void) = ^{
        UIViewController *host = ETTopViewController();
        if (host == nil) return;
        if (ETIsEditorVisible()) return;
        ETSettingsViewController *editor = [[ETSettingsViewController alloc] init];
        UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:editor];
        nav.modalPresentationStyle = UIModalPresentationPageSheet;
        [host presentViewController:nav animated:YES completion:nil];
    };

    if (ETTweakOn() && ETBool(kETLockSettings)) {
        LAContext *context = [[LAContext alloc] init];
        NSError *error = nil;
        if ([context canEvaluatePolicy:LAPolicyDeviceOwnerAuthentication error:&error]) {
            [context evaluatePolicy:LAPolicyDeviceOwnerAuthentication localizedReason:@"Unlock EmeraldTok settings" reply:^(BOOL success, NSError * _Nullable evaluationError) {
                if (!success) return;
                dispatch_async(dispatch_get_main_queue(), ^{ presentBlock(); });
            }];
            return;
        }
    }
    presentBlock();
}

static void ETPositionButtonWindow(void) {
    if (!gButtonWindow) return;
    UIScreen *screen = gButtonWindow.screen ?: [UIScreen mainScreen];
    CGRect bounds = screen.bounds;
    CGFloat fx = ETDouble(kETButtonX);
    CGFloat fy = ETDouble(kETButtonY);
    if (fx < 0.04 || fx > 0.96) fx = 0.92;
    if (fy < 0.04 || fy > 0.96) fy = 0.78;
    CGFloat halfW = gButtonWindow.bounds.size.width / 2.0;
    CGFloat halfH = gButtonWindow.bounds.size.height / 2.0;
    CGPoint center = CGPointMake(bounds.size.width * fx, bounds.size.height * fy);
    center.x = MAX(halfW + 4.0, MIN(bounds.size.width - halfW - 4.0, center.x));
    center.y = MAX(halfH + 4.0, MIN(bounds.size.height - halfH - 4.0, center.y));
    gButtonWindow.center = center;
}

static void ETEnsureButtonWindow(void) {
    UIWindowScene *scene = ETActiveWindowScene();
    if (!scene) return;
    if (gButtonWindow && gButtonWindow.windowScene == scene) return;
    if (gButtonWindow) {
        gButtonWindow.hidden = YES;
        gButtonWindow = nil;
        gButton = nil;
    }
    CGFloat diameter = ETButtonDiameter();
    UIWindow *window = [[UIWindow alloc] initWithWindowScene:scene];
    window.windowLevel = UIWindowLevelAlert + 5;
    window.backgroundColor = [UIColor clearColor];
    window.frame = CGRectMake(0, 0, diameter, diameter);

    UIViewController *root = [[UIViewController alloc] init];
    root.view.backgroundColor = [UIColor clearColor];
    window.rootViewController = root;

    UIButton *button = [UIButton buttonWithType:UIButtonTypeCustom];
    button.frame = CGRectMake(0, 0, diameter, diameter);
    button.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    button.backgroundColor = ETAccentColor();
    button.tintColor = [UIColor colorWithRed:0.027 green:0.106 blue:0.094 alpha:1.0];
    UIImage *icon = [UIImage systemImageNamed:@"gearshape.fill"];
    if (icon == nil) icon = [UIImage systemImageNamed:@"star.fill"];
    [button setImage:icon forState:UIControlStateNormal];
    button.layer.cornerRadius = diameter / 2.0;
    button.layer.shadowColor = [UIColor blackColor].CGColor;
    button.layer.shadowOpacity = 0.35;
    button.layer.shadowOffset = CGSizeMake(0, 4);
    button.layer.shadowRadius = 8;

    ETMenuButtonHandler *handler = [ETMenuButtonHandler shared];
    [button addTarget:handler action:@selector(buttonTapped) forControlEvents:UIControlEventTouchUpInside];
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:handler action:@selector(buttonPanned:)];
    [button addGestureRecognizer:pan];

    [root.view addSubview:button];
    gButtonWindow = window;
    gButton = button;
    ETPositionButtonWindow();
    window.hidden = NO;
}

void ETMenuButtonRefresh(void) {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ ETMenuButtonRefresh(); });
        return;
    }
    BOOL show = ETTweakOn() && ETBool(kETShowButton);
    if (!show) {
        if (gButtonWindow) gButtonWindow.hidden = YES;
        return;
    }
    ETEnsureButtonWindow();
    if (!gButtonWindow) return;
    gButtonWindow.hidden = NO;
    CGFloat diameter = ETButtonDiameter();
    if (!gDragging && fabs(gButtonWindow.bounds.size.width - diameter) > 0.5) {
        gButtonWindow.bounds = CGRectMake(0, 0, diameter, diameter);
        gButton.frame = gButtonWindow.bounds;
        gButton.layer.cornerRadius = diameter / 2.0;
        ETPositionButtonWindow();
    }
    if (gButton) {
        gButton.backgroundColor = ETAccentColor();
    }
}

void ETMenuButtonBootstrap(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        void (^scheduleRefresh)(void) = ^{
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.45 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                ETMenuButtonRefresh();
            });
        };
        [[NSNotificationCenter defaultCenter] addObserverForName:UIWindowDidBecomeKeyNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
            scheduleRefresh();
        }];
        [[NSNotificationCenter defaultCenter] addObserverForName:UISceneDidActivateNotification object:nil queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
            scheduleRefresh();
        }];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            ETMenuButtonRefresh();
        });
    });
}

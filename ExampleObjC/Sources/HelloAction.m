#import <ActionSupport/ActionSupport.h>
#import <UIKit/UIKit.h>

/// Shows a greeting on the lock screen for two seconds.
@interface ASPExampleObjCHelloAction : NSObject <ASPAction>
@end

@implementation ASPExampleObjCHelloAction

- (void)perform {
    NSLog(@"[ActionSupportExampleObjC] hello");
    UIWindow *window = [self lockScreenWindow];
    if (!window) return;
    UILabel *label = [UILabel new];
    label.text = @"Hello from a tweak";
    label.font = [UIFont preferredFontForTextStyle:UIFontTextStyleTitle2];
    label.textColor = UIColor.blackColor;
    label.backgroundColor = UIColor.systemYellowColor;
    label.textAlignment = NSTextAlignmentCenter;
    label.frame = CGRectMake(40, CGRectGetMidY(window.bounds), window.bounds.size.width - 80, 60);
    [window addSubview:label];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        [label removeFromSuperview];
    });
}

- (UIWindow *)lockScreenWindow {
    UIWindow *found = nil;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *window in ((UIWindowScene *)scene).windows) {
            if (!window.hidden && [NSStringFromClass(window.class) isEqualToString:@"SBCoverSheetWindow"]) found = window;
        }
    }
    return found;
}

@end

/// A toggle that only remembers its state.
@interface ASPExampleObjCStarAction : NSObject <ASPAction>
@property (nonatomic, readwrite) BOOL isOn;
@end

@implementation ASPExampleObjCStarAction

- (void)perform {
    self.isOn = !self.isOn;
    NSLog(@"[ActionSupportExampleObjC] star is %@", self.isOn ? @"on" : @"off");
}

@end

/// Shows something private, so its Info.plist entry has `ASPRequiresUnlock`. It only runs once the device is unlocked.
@interface ASPExampleObjCPrivateAction : NSObject <ASPAction>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation ASPExampleObjCPrivateAction

/// Used on the lock screen instead of the bundle's image, which the picker still needs.
- (UIImage *)image {
    return [UIImage systemImageNamed:@"lock.doc.fill"];
}

- (void)perform {
    NSLog(@"[ActionSupportExampleObjC] private note");
    UIWindowScene *scene = nil;
    for (UIScene *candidate in UIApplication.sharedApplication.connectedScenes) {
        if ([candidate isKindOfClass:UIWindowScene.class]) { scene = (UIWindowScene *)candidate; break; }
    }
    if (!scene) return;
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Private Note"
                                                                  message:@"Only you can see this."
                                                           preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
        self.window = nil;
    }]];
    self.window = [[UIWindow alloc] initWithWindowScene:scene];
    self.window.windowLevel = UIWindowLevelAlert;
    self.window.rootViewController = [UIViewController new];
    self.window.hidden = NO;
    [self.window.rootViewController presentViewController:alert animated:YES completion:nil];
}

@end

// Test driver, loaded next to ActionSupport in SpringBoard and PosterBoard. It logs to AS_LOG.
// The simulator hides quick action buttons, so it turns them on. It takes commands through the file AS_CMD.
#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>

static FILE *out;
#define LOG(...) do { fprintf(out, "[%s] %s\n", getprogname(), [NSString stringWithFormat:__VA_ARGS__].UTF8String); fflush(out); } while (0)

static id get(id object, const char *name) {
    SEL sel = sel_registerName(name);
    return [object respondsToSelector:sel] ? ((id (*)(id, SEL))objc_msgSend)(object, sel) : nil;
}

static void collect(UIView *view, NSString *name, NSMutableArray *found) {
    if ([NSStringFromClass(view.class) isEqual:name]) [found addObject:view];
    for (UIView *sub in view.subviews) collect(sub, name, found);
}

static void trace(NSString *className, const char *name, unsigned count) {
    Class cls = NSClassFromString(className);
    SEL sel = sel_registerName(name);
    Method method = class_getInstanceMethod(cls, sel);
    if (!method) { if (cls) LOG(@"MISSING %@ %s", className, name); return; }
    IMP old = method_getImplementation(method);
    IMP new = count
        ? imp_implementationWithBlock(^id(id me, id a) { id r = ((id (*)(id, SEL, id))old)(me, sel, a); LOG(@"%s %@ -> %@", name, a, r); return r; })
        : imp_implementationWithBlock(^(id me) { LOG(@"%s %@", name, me); ((void (*)(id, SEL))old)(me, sel); });
    if (!class_addMethod(cls, sel, new, method_getTypeEncoding(method))) method_setImplementation(method, new);
}

#pragma mark - Pretend passcode

static BOOL locked;

static void replace(Class cls, const char *name, id block) {
    Method method = class_getInstanceMethod(cls, sel_registerName(name));
    if (method) method_setImplementation(method, imp_implementationWithBlock(block));
}

static void lockStateChanged(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        id controller = get(UIApplication.sharedApplication, "authenticationController");
        id bag = get(NSClassFromString(@"SBFMobileKeyBag"), "sharedInstance");
        ((void (*)(id, SEL))objc_msgSend)(controller, sel_registerName("_invalidateCachedPasscodeLockState"));
        ((void (*)(id, SEL, id, id))objc_msgSend)(controller, sel_registerName("keybag:extendedStateDidChange:"), bag, get(bag, "extendedState"));
        ((void (*)(id, SEL))objc_msgSend)(controller, sel_registerName("_noteDeviceLockStateMayHaveChangedForExternalReasons"));
        LOG(@"PASSCODE locked=%d", locked);
    });
}

/// Makes SpringBoard believe a passcode is set. The simulator has no key bag, so this is the closest there is.
static void setPasscode(NSString *passcode) {
    Class bag = NSClassFromString(@"SBFMobileKeyBag");
    id (^state)(id) = ^id(id me) {
        id state = [NSClassFromString(@"SBFMutableMobileKeyBagState") new];
        ((void (*)(id, SEL, long long))objc_msgSend)(state, sel_registerName("setLockState:"), locked ? 2 : 0);
        return state;
    };
    // The simulator's class lacks this, and SpringBoard calls it.
    class_addMethod(NSClassFromString(@"SBFUserAuthenticationModelJournaledDefaults"), sel_registerName("refreshBlockedState"),
                    imp_implementationWithBlock(^(id me) {}), "v@:");
    replace(bag, "hasPasscodeSet", ^BOOL(id me) { return YES; });
    replace(bag, "state", state);
    replace(bag, "extendedState", state);
    replace(bag, "lockSkippingGracePeriod:", ^(id me, BOOL skip) { locked = YES; lockStateChanged(); });
    replace(bag, "lockSkippingGracePeriod:endingContinuityUnlock:", ^(id me, BOOL skip, BOOL end) { locked = YES; lockStateChanged(); });
    replace(bag, "unlockWithOptions:error:", ^BOOL(id me, id options, NSError *__autoreleasing *error) {
        id entered = get(options, "passcode");
        if ([entered isKindOfClass:NSData.class]) entered = [[NSString alloc] initWithData:entered encoding:NSUTF8StringEncoding];
        BOOL right = [entered isEqual:passcode];
        LOG(@"PASSCODE entered, right=%d", right);
        if (right) locked = NO;
        else if (error) *error = [NSError errorWithDomain:@"SBFMobileKeyBagErrorDomain" code:-3 userInfo:nil];
        return right;
    });
}

#pragma mark - Commands

static void state(void) {
    id cover = get(get(NSClassFromString(@"SBLockScreenManager"), "sharedInstance"), "coverSheetViewController");
    NSMutableArray *buttons = [NSMutableArray array];
    collect(((UIViewController *)cover).view, @"CSQuickActionsButton", buttons);
    for (UIView *button in buttons) {
        id action = get(button, "action");
        CGRect frame = [button convertRect:button.bounds toView:nil];
        LOG(@"BUTTON %@ x=%.0f y=%.0f hidden=%d selected=%d", action, frame.origin.x, frame.origin.y, button.hidden, ((UIControl *)button).selected);
        UIView *glyph = get(button, "glyphView");
        CGRect visible = [glyph convertRect:glyph.bounds toView:nil];
        LOG(@"GLYPH %@ bounds=%.1fx%.1f on screen=%.1fx%.1f transform=%@", glyph.class, glyph.bounds.size.width, glyph.bounds.size.height, visible.size.width, visible.size.height, NSStringFromCGAffineTransform(glyph.transform));
        for (UIView *icon in glyph.subviews) for (UIImageView *image in icon.subviews)
            if ([image isKindOfClass:UIImageView.class]) LOG(@"  IMAGE %@ frame=%@ font=%@ tint=%@", image.image, NSStringFromCGRect(image.frame), [get(icon, "font") valueForKey:@"pointSize"], image.tintColor);
        for (UIView *sub in glyph.subviews) LOG(@"  %@ frame=%@ transform=%@", sub.class, NSStringFromCGRect(sub.frame), NSStringFromCGAffineTransform(sub.transform));
    }
    LOG(@"STATE done, %lu buttons, lock screen showing=%d, passcode locked=%d", (unsigned long)buttons.count,
        ((BOOL (*)(id, SEL))objc_msgSend)(get(NSClassFromString(@"SBLockScreenManager"), "sharedInstance"), sel_registerName("isUILocked")), locked);
}

/// Fires a button through the view controller, as a real press does. For when touches can't be sent.
static void fire(BOOL trailing) {
    id cover = get(get(NSClassFromString(@"SBLockScreenManager"), "sharedInstance"), "coverSheetViewController");
    NSMutableArray *buttons = [NSMutableArray array];
    collect(((UIViewController *)cover).view, @"CSQuickActionsButton", buttons);
    [buttons sortUsingComparator:^(UIView *a, UIView *b) { return [@([a convertPoint:CGPointZero toView:nil].x) compare:@([b convertPoint:CGPointZero toView:nil].x)]; }];
    id button = trailing ? buttons.lastObject : buttons.firstObject;
    UIResponder *owner = button;
    while (owner && ![owner respondsToSelector:sel_registerName("fireActionForButton:")]) owner = owner.nextResponder;
    for (NSString *name in @[@"touchBeganForButton:", @"fireActionForButton:", @"touchEndedForButton:"]) ((void (*)(id, SEL, id))objc_msgSend)(owner, NSSelectorFromString(name), button);
    LOG(@"FIRED %@ through %@", get(button, "action"), owner.class);
}

/// Presses the Action Button for a second, through the methods SpringBoard calls for a real one. Its name changed in iOS 26.
static void press(void) {
    id app = UIApplication.sharedApplication, button = get(app, "actionHardwareButton") ?: get(app, "ringerHardwareButton");
    double delay = 0;
    for (NSString *name in @[@"performActionsForButtonDown:", @"performActionsForButtonLongPress:", @"performActionsForButtonUp:"]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, delay * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            ((void (*)(id, SEL, id))objc_msgSend)(button, NSSelectorFromString(name), nil);
            LOG(@"PRESS %@ on %@", name, button);
        });
        delay += 0.5;
    }
}

__attribute__((constructor)) static void start(void) {
    const char *path = getenv("AS_LOG");
    BOOL springBoard = !strcmp(getprogname(), "SpringBoard");
    if (!path || (!springBoard && strcmp(getprogname(), "PosterBoard"))) return;
    out = fopen(path, "a");
    if (!out) return;
    LOG(@"LOADED ActionSupport=%d", NSClassFromString(@"ActionSupportTweak") != nil);
    Method buttons = class_getClassMethod(NSClassFromString(@"CSQuickActionsViewController"), sel_registerName("deviceSupportsButtons"));
    if (buttons) method_setImplementation(buttons, imp_implementationWithBlock(^BOOL(id me) { return YES; }));
    trace(@"CSQuickActionsViewController", "_quickActionForConfiguration:", 1);
    trace(@"CSQuickActionsViewController", "_validActionForAction:", 1);
    trace(@"PRQuickActionEditingViewController", "_validateControl:", 1);
    if (!springBoard) return;
    if (strlen(getenv("AS_PASSCODE") ?: "")) setPasscode(@(getenv("AS_PASSCODE")));
    // Without a torch or camera, iOS's own actions are nil here, and it then shows neither button. Fill the gap.
    Class controller = NSClassFromString(@"CSQuickActionsViewController");
    SEL make = sel_registerName("_quickActionForConfiguration:");
    IMP old = class_getMethodImplementation(controller, make);
    method_setImplementation(class_getInstanceMethod(controller, make), imp_implementationWithBlock(^id(id me, id a) {
        return ((id (*)(id, SEL, id))old)(me, make, a) ?: [NSClassFromString(@"CSEmptyQuickAction") new];
    }));
    NSString *file = @(getenv("AS_CMD"));
    static dispatch_source_t timer;
    timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(timer, DISPATCH_TIME_NOW, NSEC_PER_SEC / 5, 0);
    dispatch_source_set_event_handler(timer, ^{
        NSString *command = [NSString stringWithContentsOfFile:file encoding:NSUTF8StringEncoding error:nil];
        if (![command hasSuffix:@"\n"]) return;
        [NSFileManager.defaultManager removeItemAtPath:file error:nil];
        if ([command hasPrefix:@"state"]) state();
        if ([command hasPrefix:@"fire leading"]) fire(NO);
        if ([command hasPrefix:@"fire trailing"]) fire(YES);
        if ([command hasPrefix:@"press"]) press();
        if ([command hasPrefix:@"changed "]) [NSNotificationCenter.defaultCenter postNotificationName:@"com.ginsu.actionsupport.action-did-change" object:[command substringFromIndex:8]];
        if ([command hasPrefix:@"recognise"]) { locked = NO; lockStateChanged(); }
    });
    dispatch_resume(timer);
}

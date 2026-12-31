//
//  ActionSupportC.h
//  ActionSupport
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// SpringBoard and PosterBoard each have some of these classes. Linking to them normally would load the other's frameworks.
#define ASP_WEAK_CLASS __attribute__((weak_import))

#pragma mark - Identities (ChronoServices)

ASP_WEAK_CLASS @interface CHSExtensionIdentity : NSObject
@property (nonatomic, readonly, nullable) NSString *extensionBundleIdentifier;
@property (nonatomic, readonly, nullable) NSString *containerBundleIdentifier;
- (instancetype)initWithExtensionBundleIdentifier:(NSString *)identifier
                        containerBundleIdentifier:(nullable NSString *)container
                                 deviceIdentifier:(nullable NSString *)device;
@end

/// What the wallpaper saves for a control.
ASP_WEAK_CLASS @interface CHSControlIdentity : NSObject
@property (nonatomic, readonly) CHSExtensionIdentity *extensionIdentity;
@property (nonatomic, readonly) NSString *kind;
@end

typedef NS_ENUM(NSUInteger, CHSControlType) {
    CHSControlTypeToggle = 1,
    CHSControlTypeButton = 2,
};

ASP_WEAK_CLASS @interface CHSControlDescriptor : NSObject
- (instancetype)initWithExtensionIdentity:(CHSExtensionIdentity *)identity
                                     kind:(NSString *)kind
                              controlType:(CHSControlType)type
                               intentType:(nullable NSString *)intentType;
@end

ASP_WEAK_CLASS @interface CHSMutableControlDescriptor : CHSControlDescriptor
@property (nonatomic, copy, nullable) NSString *displayName;
@end

/// The controls and widgets that one extension offers.
ASP_WEAK_CLASS @interface CHSWidgetExtension : NSObject
@end

ASP_WEAK_CLASS @interface CHSMutableWidgetExtension : CHSWidgetExtension
@property (nonatomic, strong, nullable) CHSExtensionIdentity *identity;
@property (nonatomic, copy, nullable) NSString *localizedDisplayName;
@property (nonatomic, copy, nullable) NSArray<CHSControlDescriptor *> *orderedControlDescriptors;
@end

#pragma mark - Drawing a control (ChronoUIServices)

ASP_WEAK_CLASS @interface CHUISControlIconView : UIView
@property (nonatomic, strong, nullable) UIFont *font;
@end

/// What a control shows. Buttons and toggles each have their own class for this.
@protocol ASPControlViewModel <NSObject>
@property (nonatomic, copy, nullable) NSString *title;
@property (nonatomic, strong, nullable) CHUISControlIconView *iconView;
@end

/// Which control to draw, and how much of it.
ASP_WEAK_CLASS @interface CHSControlInstanceIdentity : NSObject
@property (nonatomic, readonly, nullable) CHSControlIdentity *control;
- (instancetype)initWithControl:(CHSControlIdentity *)control
                    contentType:(NSUInteger)type
                 hostIdentifier:(NSString *)host
        configurationIdentifier:(NSString *)configuration;
@end

/// A live control. The picker, the wallpaper editor and the lock screen all draw one of these.
ASP_WEAK_CLASS @interface CHUISControlInstance : NSObject
@property (nonatomic, readonly, nullable) CHSControlIdentity *control;
@property (nonatomic, readonly, nullable) CHUISControlIconView *iconView;
/// Nil when only the icon was asked for, as the wallpaper editor does.
@property (nonatomic, readonly, nullable) id<ASPControlViewModel> viewModel;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithInstanceIdentity:(CHSControlInstanceIdentity *)identity NS_DESIGNATED_INITIALIZER;
- (void)activate;
@end

ASP_WEAK_CLASS @interface CHUISControlInstanceButton : CHUISControlInstance
@end

ASP_WEAK_CLASS @interface CHUISControlInstanceToggle : CHUISControlInstance
@end

#pragma mark - The picker (ControlCenterUIServices, SpringBoardHome)

/// One control in the picker.
ASP_WEAK_CLASS @interface CCUIControlIconElement : NSObject
@property (nonatomic, copy, nullable) NSString *displayName;
- (instancetype)initWithKind:(NSString *)kind
                 controlType:(CHSControlType)type
   extensionBundleIdentifier:(NSString *)extension
   containerBundleIdentifier:(NSString *)container;
@end

/// A titled group of controls in the picker.
ASP_WEAK_CLASS @interface SBHApplicationWidgetCollection : NSObject
- (instancetype)initWithCustomImage:(UIImage *)image
                iconBackgroundColor:(UIColor *)color
                        displayName:(NSString *)name
                       galleryItems:(NSArray *)items
                         vendorName:(nullable NSString *)vendor
                   uniqueIdentifier:(NSString *)identifier;
@end

#pragma mark - The lock screen (CoverSheet)

ASP_WEAK_CLASS @interface CSQuickActionControl : NSObject
@end

/// The user's choice, when it's a control.
ASP_WEAK_CLASS @interface CSQuickActionSystemControl : CSQuickActionControl
@property (nonatomic, readonly, nullable) CHSControlIdentity *controlIdentity;
@end

@class CSQuickAction;

@protocol CSQuickActionDelegate <NSObject>
@optional
- (void)isSelectedDidChangeForAction:(CSQuickAction *)action;
@end

/// What a quick action button shows and does.
ASP_WEAK_CLASS @interface CSQuickAction : NSObject
@property (nonatomic, weak, nullable) id<CSQuickActionDelegate> delegate;
@property (nonatomic, readonly, nullable) NSString *actionIdentifier;
@property (nonatomic, readonly, nullable) NSString *statisticsIdentifier;
@property (nonatomic, readonly, nullable) NSString *accessibilityIdentifier;
@property (nonatomic, readonly) BOOL supportsSelection;
@property (nonatomic, readonly) BOOL allowsInteraction;
/// 0 is normal, 1 and 2 are dimmed.
@property (nonatomic, readonly) NSInteger appearance;
@property (nonatomic, getter=isSelected) BOOL selected;
- (void)touchBegan;
- (void)touchEnded;
- (void)fireAction NS_SWIFT_NAME(fireAction());
@end

/// A control from an extension. Its button shows the control instance's icon view.
ASP_WEAK_CLASS @interface CSSystemQuickAction : CSQuickAction
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithQuickActionControlIdentity:(CHSControlIdentity *)identity
                                          instance:(CHUISControlInstance *)instance
                                          delegate:(nullable id)delegate NS_DESIGNATED_INITIALIZER;
@end

/// Shows no button.
ASP_WEAK_CLASS @interface CSEmptyQuickAction : CSQuickAction
@end

#pragma mark - Unlocking (SpringBoard, SpringBoardServices)

ASP_WEAK_CLASS @interface SBFUserAuthenticationController : NSObject
- (BOOL)hasPasscodeSet;
/// True once a passcode, Face ID or Touch ID is accepted, even while the lock screen is still showing.
- (BOOL)isAuthenticated;
@end

@protocol ASPSpringBoardApplication <NSObject>
@optional
- (nullable SBFUserAuthenticationController *)authenticationController;
@end

/// Asks for the passcode or Face ID. iOS uses this for its own controls.
ASP_WEAK_CLASS @interface SBSLockScreenService : NSObject
/// Calls back on a background queue, with false if the user cancels.
- (void)requestPasscodeUnlockUIWithOptions:(nullable id)options
                            withCompletion:(void (^)(BOOL unlocked))completion
    NS_SWIFT_NAME(requestPasscodeUnlockUI(options:completion:));
/// It must be called before the object is released.
- (void)invalidate;
@end

NS_ASSUME_NONNULL_END

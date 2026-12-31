//
//  ActionSupport.h
//  ActionSupport
//
//  The only file a provider needs. It has no code, so there's nothing to link to.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// One action, for the lock screen, Control Centre and the Action Button.
///
/// Name the class in your bundle's Info.plist. ActionSupport creates one instance in SpringBoard, the first time
/// one of them needs it, and calls it on the main thread. It isn't loaded for the pickers.
@protocol ASPAction <NSObject>

/// Called when the user presses and holds the button on the lock screen or the Action Button, or taps it in Control Centre.
/// This can be while the device is locked. Set `ASPRequiresUnlock` in Info.plist to have iOS unlock it first.
- (void)perform;

@optional

/// For actions with `ASPToggle`. The button is highlighted while this is true, and read again after `perform`.
@property (nonatomic, readonly) BOOL isOn;

/// Replaces the images from Info.plist everywhere but the pickers and wallpaper editor, which never load this class.
/// It can be any image, including an SF Symbol, and is read again after `perform`.
///
/// Images are drawn in one colour, like Apple's icons. Use `UIImageRenderingModeAlwaysOriginal` to keep an image's own colours.
@property (nonatomic, readonly, nullable) UIImage *image;

/// A finger went down on the lock screen button, or came up. Neither means the action fired. Only the lock screen calls these.
- (void)touchBegan;
- (void)touchEnded;

@end

/// Post this to the default `NSNotificationCenter` in SpringBoard when `isOn` or `image` changes by itself.
/// Set the object to the action's identifier.
static NSString *const ASPActionDidChangeNotification = @"com.ginsu.actionsupport.action-did-change";

NS_ASSUME_NONNULL_END

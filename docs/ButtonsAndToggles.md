# Buttons and toggles

Each action is a class that conforms to `ASPAction`. Only `perform` is required.

## Buttons

```swift
import ActionSupportAPI

@objc(MyHelloAction)
final class HelloAction: NSObject, ASPAction {
    func perform() {
        NSLog("Hello")
    }
}
```

```objc
#import <ActionSupport/ActionSupport.h>

@interface MyHelloAction : NSObject <ASPAction>
@end

@implementation MyHelloAction

- (void)perform {
    NSLog(@"Hello");
}

@end
```

## Toggles

Set `ASPToggle` in Info.plist:

```xml
<key>ASPToggle</key>
<true/>
```

Then add `isOn`, and change it in `perform`:

```swift
import ActionSupportAPI

@objc(MyStarAction)
final class StarAction: NSObject, ASPAction {
    private(set) var isOn = false

    func perform() {
        isOn.toggle()
    }
}
```

```objc
#import <ActionSupport/ActionSupport.h>

@interface MyStarAction : NSObject <ASPAction>
@property (nonatomic, readwrite) BOOL isOn;
@end

@implementation MyStarAction

- (void)perform {
    self.isOn = !self.isOn;
}

@end
```

`isOn` is read again after `perform`. If it changes at any other time, [say so](Updating.md).

ActionSupport doesn't save the state. Save it yourself if it should survive a respring.

See Say Hello and Star in the [Swift](../ExampleSwift/Sources/HelloAction.swift) or [Objective-C](../ExampleObjC/Sources/HelloAction.m) example for a working button and toggle.

## Everything in `ASPAction`

| Member | Required | Description |
|--------|----------|-------------|
| `perform` | Yes | Runs the action |
| `isOn` | No | Whether a toggle is on. Ignored without `ASPToggle` |
| `image` | No | An [icon](Icons.md#from-code) from code |
| `touchBegan`, `touchEnded` | No | A finger went down on the lock screen button, or came up. Neither means the action ran |

## Good to know

- Your code runs in SpringBoard, on the main thread.
- It can run while the device is locked. See [Asking for unlock](Unlocking.md).
- There's one instance of each action, shared by every place it appears. It's created when first needed, with `init`, and kept until SpringBoard restarts.

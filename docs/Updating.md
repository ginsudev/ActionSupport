# Updating

`isOn` and `image` are read again after `perform`. If they change at any other time, post `ASPActionDidChangeNotification` with the action's `ASPIdentifier` as the object. ActionSupport then redraws the action everywhere it's shown.

## Example

This toggle follows Low Power Mode, even when it's changed in Settings. iOS tells your class about the change, and your class tells ActionSupport.

```swift
import ActionSupportAPI

@objc(MyLowPowerAction)
final class LowPowerAction: NSObject, ASPAction {
    var isOn: Bool { ProcessInfo.processInfo.isLowPowerModeEnabled }

    override init() {
        super.init()
        NotificationCenter.default.addObserver(
            forName: .NSProcessInfoPowerStateDidChange, object: nil, queue: .main
        ) { _ in
            NotificationCenter.default.post(
                name: Notification.Name(ASPActionDidChangeNotification),
                object: "com.example.myactions.lowpower"
            )
        }
    }

    func perform() {
        // Switch Low Power Mode on or off here.
    }
}
```

```objc
#import <ActionSupport/ActionSupport.h>

@interface MyLowPowerAction : NSObject <ASPAction>
@end

@implementation MyLowPowerAction

- (BOOL)isOn {
    return NSProcessInfo.processInfo.lowPowerModeEnabled;
}

- (instancetype)init {
    if (self = [super init]) {
        [NSNotificationCenter.defaultCenter addObserverForName:NSProcessInfoPowerStateDidChangeNotification
                                                        object:nil
                                                         queue:NSOperationQueue.mainQueue
                                                    usingBlock:^(NSNotification *notification) {
            [NSNotificationCenter.defaultCenter postNotificationName:ASPActionDidChangeNotification
                                                              object:@"com.example.myactions.lowpower"];
        }];
    }
    return self;
}

- (void)perform {
    // Switch Low Power Mode on or off here.
}

@end
```

- Read the real state in `isOn`, as here. Your class is only created when it's first needed, so it misses earlier changes.
- There's no need to remove the observer. The instance is kept until SpringBoard restarts.

## When to post it

| Change | Post it? |
|--------|----------|
| Inside `perform`, before it returns | No |
| Later, such as after a timer or network request | Yes |
| From somewhere else, such as a system setting or your tweak's settings | Yes |

If you store the state yourself, change it first, then post.

## Other processes

`NSNotificationCenter` only works within one process, so post `ASPActionDidChangeNotification` from SpringBoard. If the change happens in another process, such as Settings, send a Darwin notification from there. Observe it in your class with `CFNotificationCenterGetDarwinNotifyCenter`, then post `ASPActionDidChangeNotification`.

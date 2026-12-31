# Updating

`isOn` and `image` are read again after `perform`. If they change at any other time, post `ASPActionDidChangeNotification` with the action's `ASPIdentifier` as the object.

## Example

This toggle switches itself off after a minute:

```swift
import ActionSupportAPI

@objc(MyMinuteAction)
final class MinuteAction: NSObject, ASPAction {
    private(set) var isOn = false
    private var timer: Timer?

    func perform() {
        isOn.toggle()
        timer?.invalidate()
        guard isOn else { return }
        timer = .scheduledTimer(withTimeInterval: 60, repeats: false) { [weak self] _ in
            self?.isOn = false
            NotificationCenter.default.post(
                name: Notification.Name(ASPActionDidChangeNotification),
                object: "com.example.myactions.minute"
            )
        }
    }
}
```

```objc
#import <ActionSupport/ActionSupport.h>

@interface MyMinuteAction : NSObject <ASPAction>
@property (nonatomic, readwrite) BOOL isOn;
@property (nonatomic, strong) NSTimer *timer;
@end

@implementation MyMinuteAction

- (void)perform {
    self.isOn = !self.isOn;
    [self.timer invalidate];
    if (!self.isOn) return;
    __weak typeof(self) weakSelf = self;
    self.timer = [NSTimer scheduledTimerWithTimeInterval:60 repeats:NO block:^(NSTimer *timer) {
        weakSelf.isOn = NO;
        [NSNotificationCenter.defaultCenter postNotificationName:ASPActionDidChangeNotification
                                                          object:@"com.example.myactions.minute"];
    }];
}

@end
```

## When to post it

| Change | Post it? |
|--------|----------|
| Inside `perform`, before it returns | No |
| Later, such as after a timer or network request | Yes |
| From somewhere else, such as your tweak's settings | Yes |

- Post it from SpringBoard. It doesn't cross to other processes.
- Change the state first, then post.
- It updates every place the action is shown.

# Asking for unlock

Actions run while the device is locked, so anyone holding it can use them. Set `ASPRequiresUnlock` for anything that shows private information, or changes something a stranger shouldn't.

## Example

```xml
<key>ASPRequiresUnlock</key>
<true/>
```

That's all. There's nothing to add to the class. Private Note in [ExampleSwift](../ExampleSwift) and [ExampleObjC](../ExampleObjC) uses it.

## What happens

| Device | Result |
|--------|--------|
| Locked | iOS asks the user to unlock, then `perform` runs |
| Locked, and the user cancels | `perform` doesn't run, and a toggle stays as it was |
| Already unlocked | `perform` runs straight away |
| No passcode set | `perform` runs straight away |

After unlocking, the user is still on the lock screen, not the Home Screen.

> **Warning:** Only `perform` waits for the unlock, so a toggle doesn't change until then. Its icon and on or off state still show while locked, so don't put anything private in them. `touchBegan` and `touchEnded` don't wait either.

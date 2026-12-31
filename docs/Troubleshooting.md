# Troubleshooting

ActionSupport logs problems with your class from SpringBoard. Search the device's log for `[ActionSupport]`.

## It isn't in the picker

- The bundle is in `/Library/ActionSupport/Actions` (inside `/var/jb` on rootless), and its name ends in `.bundle`.
- Info.plist has a `CFBundleIdentifier`.
- The action has `ASPIdentifier`, `ASPTitle` and `ASPClass`, all spelt correctly.
- SpringBoard, PosterBoard and Settings have [restarted](Packaging.md#restarting) since you installed it.

## It's in the picker, but does nothing or has no button

Your class couldn't be loaded. Look for one of these in the log:

| Message | Fix |
|---------|-----|
| `Couldn't load …` | Check `CFBundleExecutable` matches `BUNDLE_NAME`, and that you built for `arm64` and `arm64e` |
| `… has no ASPAction class named …` | Check `ASPClass` matches the name in `@objc(…)` or `@interface`, and that the class conforms to `ASPAction` |

On the lock screen and the Action Button, also check you're pressing and holding. A tap does nothing.

## The icon is a puzzle piece

- **In the pickers:** set [`ASPImageName`](Icons.md#from-the-bundle). `image` isn't used there.
- **Everywhere:** check the name has no `@2x` or `.png`, and that the images are in `Resources`.

## A toggle doesn't light up

- Set `ASPToggle` in Info.plist. Without it, `isOn` is ignored.
- If the state changes outside `perform`, [post the notification](Updating.md).

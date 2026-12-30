# ActionSupport design

ActionSupport lets any tweak add its own quick actions to the iOS lock screen, listed in Apple's own picker next to Flashlight and Camera. It's for iOS 18 and later. This document covers how iOS does it, the design I recommend, and what has and hasn't been proven.

**Recommendation:** add entries for bundles found on disk, as CCSupport does. Don't use real WidgetKit extensions. The prototype in this folder does this and works on iOS 18.5, 26.5 and 27.3 simulators. It hasn't run on a real device.

How each claim is known:

- **Seen**: watched in a running simulator.
- **Read**: from disassembly or class lists only.
- **Unknown**: needs a real device, or wasn't tried.

## What was proven

The same code ran on all three versions, with real touches on the simulator's screen.

| Check | 18.5 | 26.5 | 27.3 |
|---|---|---|---|
| Section, names and icons in Apple's picker | Yes | Yes | Yes |
| Chosen action shows in the editor and saves | Yes | Yes | Yes |
| Still there after restarting SpringBoard and PosterBoard | Yes | Yes | Yes |
| Shows on the lock screen | Yes | Yes | Yes |
| Press and hold runs it | Yes (button and toggle) | Yes (button) | Yes (toggle) |
| A short tap doesn't run it | Yes | Not tried | Not tried |
| ActionSupport removed: no button, no crash | Yes | Yes | Yes |
| Provider removed: no button, no crash | Yes | Yes | Yes |
| Put back: the button returns | Yes | Yes | Yes |

"Removed" means restarting without loading ActionSupport, or with an empty provider folder. No package was uninstalled.

Two things were forced, because the simulator has no torch or camera: iOS was told the device supports quick actions, and an empty slot stood in for the missing flashlight. Both are in the test driver (`Simulator/driver.m`), not in ActionSupport.

The rootful and rootless packages both build, for arm64 and arm64e. Neither has been installed.

Pictures are in [Screenshots](Screenshots).

## 1. What CCSupport does

[CCSupport](https://github.com/opa334/CCSupport) is MIT licensed. I read it for reference and reused no code.

It loads into SpringBoard and Settings, and accepts two kinds of module:

- **Module bundles** in `/Library/ControlCenter/Bundles`. It hooks `+[CCSModuleRepository _defaultModuleDirectories]` to add the folder, and turns off Apple's allow list.
- **Providers** in `/Library/ControlCenter/CCSupport_Providers`. The bundle's main class says how many modules it has, and gives each one's identifier, name and instance.

It also saves the layout to its own file, so Apple's file never mentions a third-party module.

| Idea | Used here? |
|---|---|
| Developers ship a bundle in a known folder and depend on the library | Yes |
| Several actions from one bundle | Yes, as a list in Info.plist |
| Safe to uninstall | Yes, but no separate file is needed. See section 3 |
| Provider code tells the picker what it offers | No. Info.plist does, so provider code never loads in the picker |
| Turning off an allow list | Not needed. There isn't one |

## 2. The picker

The wallpaper editor and picker run in `com.apple.PosterBoard`, not in SpringBoard or in the wallpaper's own extension (**Seen** on all three versions). The steps below were traced on 18.5, and the hooks work on the other two.

1. `PREditingSceneViewController` (PosterKit) opens `CCUIControlsGalleryViewController` (ControlCenterUIServices). Control Centre uses the same gallery (**Read**).
2. `ControlsGalleryManager` fills it, using the home screen's Add Widget sheet. Each entry is a `CCUIControlIconElement`, and each section an `SBHApplicationWidgetCollection`.
3. Apple's entries come from `CHSWidgetExtensionProvider`, which gets a list of installed extensions from `chronod`. Each has `CHSControlDescriptor`s.
4. The sheet also asks `customApplicationWidgetCollectionsForAddWidgetSheetConfigurationManager:` for extra sections, and Apple returns none.

Step 4 is where ActionSupport adds its sections. That's enough to list them, but the icons stay blank until the extension provider knows the controls too. So there are two more hooks, on `extensions` and `controlDescriptorForControl:`. The icon and name come from hooks on `CHUISControlInstanceButton` and `CHUISControlInstanceToggle`, which would otherwise ask an extension that doesn't exist.

ActionSupport asks for the section regardless of who opened the gallery. The hooks only load in PosterBoard, so Control Centre isn't affected.

## 3. How the choice is saved

`PRPosterQuickActionsConfiguration` holds a left and a right `PRQuickActionControlConfiguration`. Each one has a category, a control type (toggle is 1, button is 2) and a `CHSControlIdentity`: extension identifier, app identifier and kind. It belongs to the wallpaper, so each lock screen has its own.

iOS saves any identity it's given. ActionSupport uses:

| Field | Value |
|---|---|
| App identifier | `com.ginsu.actionsupport`, which is deliberately not a real app |
| Extension identifier | the provider's bundle identifier |
| Kind | the action's identifier |

**What happens to an unknown control** depends on whether its app exists:

| Situation | Editor (`_validateControl:`) | Lock screen (`_validActionForAction:`) |
|---|---|---|
| Control is found | Kept | Kept |
| Control missing, app installed | Kept (**Read**) | Kept (**Read**) |
| Control missing, app missing | Dropped (**Seen**) | Hidden, saved choice untouched (**Seen**) |
| App locked or hidden | Dropped (**Read**) | Hidden (**Read**) |

This is why the app identifier isn't a real one. If ActionSupport or a provider is uninstalled, iOS hides the button without any help from us. If it's reinstalled, the button comes back.

**The exception:** opening the wallpaper editor and pressing Done while it's missing saves an empty slot, so the choice is lost (**Seen** on 18.5). That's reasonable, because the user can see the slot is empty.

## 4. The lock screen button

This part runs in SpringBoard.

1. `-[CSQuickActionsViewController _quickActionForConfiguration:]` turns each saved choice into a `CSQuickAction`.
2. `_validActionForAction:` hides ones whose app is missing. It only checks Apple's own classes.
3. `CSQuickActionsView` draws the buttons, and calls `fireAction` after a press and hold.

ActionSupport hooks step 1. If the identity is one of ours and its provider is installed, it returns its own `CSQuickAction` subclass, which calls the developer's class. Otherwise it leaves everything to iOS. The highlight for toggles, the press animation and the layout are all Apple's.

## 5. Bundles on disk or real control extensions

| | Bundles on disk (recommended) | WidgetKit control extensions |
|---|---|---|
| Developer ships | A bundle with an Info.plist and one class | An app containing a control extension, App Intents and signing entitlements |
| Runs in | SpringBoard, so it can do anything a tweak can | A sandboxed extension. It has to message SpringBoard to do tweak things |
| Appears on the home screen | No | The app does, unless it's hidden |
| Depends on private API | Yes: 11 hooked methods in 6 classes | Almost none |
| After an iOS update | May break. All 11 have the same types in 18.0, 18.5, 26.5 and 27.3 | Should keep working |
| Slow or faulty code | Can hang or crash SpringBoard | Can't |
| Also in Control Centre and on the Action Button | No, but could be added | Yes |
| Uninstalling | iOS hides the button | iOS hides the button |
| Proven | In simulators | Not tried. Whether `chronod` accepts an extension installed by a jailbreak is **Unknown** |

Real extensions are sturdier, but they move the hard part to every developer, and all of them would still need a tweak in SpringBoard to do the work. There's also nothing for a library to do: a developer can already ship one without ActionSupport.

Having ActionSupport ship one companion app with a control for every provider doesn't work well either. An extension's controls are fixed when it's built, so all providers would share one configurable control instead of having their own entries.

## 6. For developers

A provider is a bundle in `/Library/ActionSupport/Actions` (`/var/jb/Library/ActionSupport/Actions` on rootless). Its package depends on `com.ginsu.actionsupport`.

### Info.plist

`CFBundleIdentifier` and `CFBundleExecutable` are required. `CFBundleDisplayName` is the section's name in the picker. `ASPActions` is a list with one dictionary for each action:

| Key | Required | Meaning |
|---|---|---|
| `ASPIdentifier` | Yes | Saved with the user's choice, so never change it |
| `ASPTitle` | Yes | Name in the picker. Looked up in the bundle's `Localizable.strings` |
| `ASPClass` | Yes | Objective-C name of the class |
| `ASPSymbolName` | No | SF Symbol. A puzzle piece if missing |
| `ASPSelectedSymbolName` | No | SF Symbol while a toggle is on |
| `ASPToggle` | No | The action has an on and off state |

### The class

[`ActionSupport.h`](Headers/ActionSupport/ActionSupport.h) has the protocol. It has no code, so there's nothing to link to.

```swift
import ActionSupportAPI

@objc(MyMuteAction)
final class MuteAction: NSObject, ASPAction {
    private(set) var isOn = false      // Only for toggles
    func perform() { isOn.toggle() }   // Press and hold
}
```

Optional extras are `symbolName`, to change the icon as things happen, and `touchBegan` and `touchEnded`. If the state changes by itself, post `ASPActionDidChangeNotification` with the action's identifier.

iOS runs quick actions on a press and hold, never a tap, so the protocol has one `perform` and not separate tap and hold methods.

There's one instance of each class. It's created the first time a lock screen needs it, and stays until SpringBoard restarts. [Example](Example) is a complete provider with a button and a toggle.

### What providers should know

- The code runs in SpringBoard, on the main thread, and also **while the device is locked**. ActionSupport doesn't ask for a passcode.
- Installing or removing a provider needs SpringBoard and PosterBoard to restart. The Makefile's `INSTALL_TARGET_PROCESSES` does both.

## Needs a real device

In the order I'd check them:

1. **Can PosterBoard read the providers?** It's sandboxed, and its file exceptions cover `/Applications` but not `/Library` or `/var/jb` (checked in the 18.5 and 26.5 simulators). Many jailbreaks allow `/var/jb` for processes they load tweaks into, so it may just work. If not, SpringBoard can read the plists and pass them on, or libSandy can grant access. Only `ProviderResolver` would change.
2. **Do tweaks load into PosterBoard?**
3. **The two buttons together**, with a real flashlight and camera.
4. **`chronod`.** The editor stores an identity it has never heard of. Nothing went wrong in the simulator.
5. **With a passcode**, with Always-On, and haptics.

Also not tried: iOS 18.0 (all 11 methods are in its class list), iPad, searching in the picker, and a provider that crashes or won't load.

## Decisions for you

1. **Is adding entries from disk the right route?** Everything here assumes so.
2. **Should an action be able to ask for the passcode first?** I'd add an optional `ASPRequiresUnlock` key before the first release. Without it, each developer has to handle locked devices alone.
3. **Names.** `ActionSupport`, the `ASP` prefix, the folder and the plist keys are hard to change once others use them.
4. **Icons.** Only SF Symbols for now. Custom images could be added, but would need the button's own drawing to be hooked.
5. **Control Centre and the Action Button.** Control Centre uses the same gallery, so its picker could list the same actions. Running them from there is a separate piece of work.

## What's in this folder

| Folder | Contents |
|---|---|
| `ActionSupport` | The tweak, for SpringBoard and PosterBoard |
| `Headers` | The protocol developers use |
| `Example` | An example provider, with its own package |
| `Simulator` | Builds and runs it all in a simulator, without a jailbreak |

`ActionSupport` isn't linked to Apple's private frameworks. Its private classes are weak and found at run time in frameworks the process already has. That keeps CoverSheet out of PosterBoard, and avoids `ChronoServices.tbd` in the 26.5 SDK, which the linker rejects.

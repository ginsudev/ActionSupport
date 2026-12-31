# ActionSupport design

ActionSupport lets any tweak add its own actions to the iOS lock screen, Control Centre and the Action Button, listed in Apple's own pickers next to Flashlight and Camera. It's for iOS 18 and later. This document covers how iOS does it, the chosen design, and what has and hasn't been proven.

**Decided:** add entries for bundles found on disk, as CCSupport does, not real WidgetKit extensions. The prototype in this folder does this and works on iOS 18.5, 26.5 and 27.3 simulators. It also runs on a RootHide virtual iPhone with 27.3.1, but hasn't been tried on a physical device.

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
| `ASPRequiresUnlock`, locked: iOS asks for the passcode first, then it runs | Yes | Yes | Yes |
| Passcode screen left without unlocking: it doesn't run | Yes (Cancel, wrong passcode) | Yes (screen turned off) | Yes (screen turned off) |
| Already unlocked, still on the lock screen: runs without asking | Yes | Not tried | Yes |
| No passcode set: runs without asking | Yes | Not tried | Not tried |
| Without the key, locked: runs without asking | Not tried | Yes | Not tried |

In Control Centre:

| Check | 18.5 | 26.5 | 27.3 |
|---|---|---|---|
| Sections, names and icons in the picker | Yes | Yes | Yes |
| A button and a toggle run, and the toggle lights up | Yes | Yes | Yes |
| Made wider, it shows its title | Yes (earlier build) | Yes | Yes |
| In step with the same action on the lock screen, both ways | Yes | Yes | Yes |
| Still there after restarting SpringBoard | Yes | Yes | Yes |
| `ASPRequiresUnlock`, locked: iOS asks for the passcode first, then it runs | Yes | Yes | Yes |
| Passcode screen left without unlocking: it doesn't run | Yes | Yes | Yes |

On the Action Button, with a simulated press:

| Check | 18.5 | 26.5 | 27.3 |
|---|---|---|---|
| Sections, names and icons in the picker in Settings | Yes | Yes | Yes |
| A button and a toggle run | Yes | Yes | Yes |
| The Dynamic Island shows the icon, and On or Off | Yes | Yes | Yes |
| Still chosen after restarting SpringBoard | Yes | Yes | Yes |
| `ASPRequiresUnlock`, locked: iOS asks for the passcode first, then it runs | Yes | Yes | Yes |
| Passcode screen left without unlocking: it doesn't run | Yes | Yes | Yes |
| ActionSupport removed: a press does nothing, no crash | Yes | Yes | Yes |
| Put back: it works again | Yes | Yes | Yes |
| Apple's Silent Mode and Dark Mode still work | Yes, see below | Yes, see below | Yes, see below |

Once on each version, a press of Apple's Dark Mode changed the setting but not the screen until SpringBoard restarted. It followed a restart with the Private Note alert still open. Repeating the steps twice on 18.5 didn't bring it back, so the cause is **Unknown**.

"Removed" means restarting without loading ActionSupport, or with an empty provider folder. No package was uninstalled.

Most of this was with the Swift example. The Objective-C one was tried on 18.5 only: all three of its actions ran, listed next to the Swift ones and with one on each side of the lock screen.

Two things were forced, because the simulator has no torch or camera: iOS was told the device supports quick actions, and an empty slot stood in for the missing flashlight. Both are in the test driver (`Simulator/driver.m`), not in ActionSupport.

Simulators have no passcode either, so the driver pretends one is set. The passcode screen and the unlocking are iOS's own, but the check of the passcode isn't. On 26.5 and 27.3, the key was turned on for an existing example action.

The rootful, rootless and RootHide packages all build, for arm64 and arm64e. Only the RootHide one has been installed, before the Action Button was added.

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

1. `PREditingSceneViewController` (PosterKit) opens `CCUIControlsGalleryViewController` (ControlCenterUIServices). Control Centre uses the same gallery, in SpringBoard (**Seen**).
2. `ControlsGalleryManager` fills it, using the home screen's Add Widget sheet. Each entry is a `CCUIControlIconElement`, and each section an `SBHApplicationWidgetCollection`.
3. Apple's entries come from `CHSWidgetExtensionProvider`, which gets a list of installed extensions from `chronod`. Each has `CHSControlDescriptor`s.
4. The sheet also asks `customApplicationWidgetCollectionsForAddWidgetSheetConfigurationManager:` for extra sections, and Apple returns none.

Step 4 is where ActionSupport adds its sections. That's enough to list them, but the icons stay blank until the extension provider knows the controls too. So there are two more hooks, on `extensions` and `controlDescriptorForControl:`. Both are needed, because Apple's `controlDescriptorForControl:` reads a private list and not `extensions` (**Read** on 18, 26 and 27).

Each control on screen is a `CHUISControlInstance`, and all of them are made by `+[CHUISControlInstanceFactory instanceOfType:instanceIdentity:]` (**Read** on 26.5). ActionSupport hooks that and returns its own subclass for its actions. Apple's version asks the control's extension for a name and icon in `activate`. Ours fills them in there instead.

That's a class method, so the hook's type is `NSObject.Type.self`, which needs Shook from 31 December 2026 or later. An older one compiles it but hooks nothing.

The same hooks load in PosterBoard for the lock screen's picker, in SpringBoard for Control Centre's and in Settings for the Action Button's.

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
2. `_validActionForAction:` hides controls whose app is missing.
3. `CSQuickActionsView` draws the buttons, and calls `fireAction` after a press and hold.

ActionSupport hooks step 1. If the identity is one of ours and its provider is installed, it returns its own `CSSystemQuickAction` subclass, which calls the developer's class. Otherwise it leaves everything to iOS. The highlight for toggles, the press animation and the layout are all Apple's.

`CSSystemQuickAction` is Apple's class for controls. Its button shows the control instance's `iconView`, which can be any view, so ours shows the same icon view as the picker and editor. A plain `CSQuickAction` can only name an SF Symbol.

Being treated as a real control has two effects:

- Step 2 checks that the control exists, so the `controlDescriptorForControl:` hook from section 2 loads in SpringBoard too.
- SpringBoard tells `chronod` about it. `chronod` logs that it can't find the extension, and stops (**Seen** on all three versions).

### Asking for the passcode

Apple's controls get this from their App Intent's `authenticationPolicy`, and iOS then shows the passcode screen itself (**Read**). Our actions have no App Intent, so `ASPRequiresUnlock` does the same job:

1. If SpringBoard's `SBFUserAuthenticationController` says a passcode is set and the user isn't authenticated, the device is locked. If it can't say, it counts as locked.
2. `SBSLockScreenService` shows iOS's passcode screen, as Apple's own prompt can (**Read**). With Face ID it should try that first (**Unknown**).
3. The action runs only if that reports success. If the service is missing, it doesn't run.

After the passcode, the user is back on the unlocked lock screen, not the Home Screen.

## 5. Control Centre

This also runs in SpringBoard, and needs no hooks of its own. The picker and factory hooks from section 2 are enough, because Control Centre makes its controls with the same factory and saves the same identity.

Our `CHUISControlInstance` subclasses do the rest:

- **Title, icon and state.** Apple's instance has no view model until the control's extension sends one. Ours makes its own, and its `state` is what lights up a toggle.
- **A tap.** Control Centre calls `performControlActionWithCompletion:`, which runs the developer's class. `ASPRequiresUnlock` works as it does on the lock screen.
- **Changes.** Control Centre registers as an observer, and ours tells it when the state or image changes.

An action can be on the lock screen and in Control Centre at once. Both use the same instance of the developer's class, and running it posts `ASPActionDidChangeNotification`, so they stay in step.

**The exception:** Control Centre keeps its layout in `ControlsIconState.plist`, and iOS deletes entries it can't find (**Seen**). So if SpringBoard starts without ActionSupport, as in safe mode, the controls have to be added again. The lock screen doesn't have this problem.

## 6. The Action Button

Its picker is in the Settings app, which opens the same gallery itself, so the hooks from section 2 load there too. They're also enough to save the choice: Settings writes the control's identity to SpringBoard's preferences (`configuredActionArchive`).

The rest runs in SpringBoard:

1. `SBControlSystemAction` makes the control with the same factory, so it gets one of our instances.
2. Before each press, `SBSystemActionControl` checks that the app the control belongs to is installed, and refuses if it isn't (**Seen**). Ours doesn't exist, so ActionSupport hooks `-[SBSystemAction hostBundleRequiresValidation]` to skip that check for its actions.
3. A press and hold calls `performControlActionWithCompletion:`, as a tap in Control Centre does. `ASPRequiresUnlock` works as it does there.

The Dynamic Island shows our icon, and On or Off for a toggle. It stays black while a toggle is on, unlike Control Centre's button, so the icon stays white there.

If ActionSupport is missing, step 2 refuses the press and the choice stays saved (**Seen** on all three versions). A missing provider should be the same (**Read**).

## 7. Bundles on disk or real control extensions

| | Bundles on disk (chosen) | WidgetKit control extensions |
|---|---|---|
| Developer ships | A bundle with an Info.plist and one class | An app containing a control extension, App Intents and signing entitlements |
| Runs in | SpringBoard, so it can do anything a tweak can | A sandboxed extension. It has to message SpringBoard to do tweak things |
| Appears on the home screen | No | The app does, unless it's hidden |
| Depends on private API | Yes: 6 hooked methods in 5 classes | Almost none |
| After an iOS update | May break. All 6 have the same types in 18.0, 18.5, 26.5 and 27.3 | Should keep working |
| Slow or faulty code | Can hang or crash SpringBoard | Can't |
| Also in Control Centre | Yes | Yes |
| Also on the Action Button | Yes | Yes |
| Uninstalling | iOS removes the button | iOS removes the button |
| Proven | In simulators and on a virtual iPhone | Not tried. Whether `chronod` accepts an extension installed by a jailbreak is **Unknown** |

Real extensions are sturdier, but they move the hard part to every developer, and all of them would still need a tweak in SpringBoard to do the work. There's also nothing for a library to do: a developer can already ship one without ActionSupport.

Having ActionSupport ship one companion app with a control for every provider doesn't work well either. An extension's controls are fixed when it's built, so all providers would share one configurable control instead of having their own entries.

## 8. For developers

A provider is a bundle in `/Library/ActionSupport/Actions` (`/var/jb/Library/ActionSupport/Actions` on rootless, or inside the `.jbroot-` folder on RootHide). Its package depends on `com.ginsu.actionsupport`.

### Info.plist

`CFBundleIdentifier` and `CFBundleExecutable` are required. The identifier is saved with the user's choice too, so never change it. `CFBundleDisplayName` is the section's name in the picker. `ASPActions` is a list with one dictionary for each action:

| Key | Required | Meaning |
|---|---|---|
| `ASPIdentifier` | Yes | Saved with the user's choice, so never change it |
| `ASPTitle` | Yes | Name in the picker. Looked up in the bundle's `Localizable.strings` |
| `ASPClass` | Yes | Objective-C name of the class |
| `ASPImageName` | No | Image in the bundle, without the extension: `Star` for `Star@2x.png` and `Star@3x.png`. A puzzle piece if missing |
| `ASPSelectedImageName` | No | Image while a toggle is on. The same as `ASPImageName` if missing |
| `ASPToggle` | No | The action has an on and off state |
| `ASPRequiresUnlock` | No | While the device is locked, ask for Face ID or the passcode before running. Off by default |

### The class

[`ActionSupport.h`](Headers/ActionSupport/ActionSupport.h) has the protocol. It has no code, so there's nothing to link to.

```swift
import ActionSupportAPI

@objc(MyMuteAction)
final class MuteAction: NSObject, ASPAction {
    private(set) var isOn = false      // Only for toggles
    func perform() { isOn.toggle() }
}
```

```objc
#import <ActionSupport/ActionSupport.h>

@interface MyMuteAction : NSObject <ASPAction>
@property (nonatomic, readwrite) BOOL isOn;    // Only for toggles
@end

@implementation MyMuteAction
- (void)perform { self.isOn = !self.isOn; }
@end
```

Optional extras are `image` (see below), and `touchBegan` and `touchEnded`, which only the lock screen calls. If the state or image changes by itself, post `ASPActionDidChangeNotification` with the action's identifier.

The lock screen and the Action Button run actions on a press and hold, never a tap, and Control Centre on a tap. So the protocol has one `perform` and not separate tap and hold methods.

There's one instance of each class. It's created the first time the lock screen, Control Centre or the Action Button needs it, and stays until SpringBoard restarts. [ExampleSwift](ExampleSwift) and [ExampleObjC](ExampleObjC) are the same complete provider in each language, with a button, a toggle and an action that needs unlocking.

### Images

There are two ways to give an action an icon, and it can use both:

| | Pickers and editor | Lock screen, Control Centre and Action Button |
|---|---|---|
| `ASPImageName` in Info.plist | Yes | Yes |
| `image` in the class | No, provider code never loads there | Yes, and it's used first |

```swift
var image: UIImage? { UIImage(systemName: isOn ? "star.fill" : "star") }
```

- `image` can be any `UIImage`, including an SF Symbol. An action with only this shows a puzzle piece in the picker and editor.
- It's read again after `perform`, so it can depend on `isOn`. It replaces both of the bundle's images.
- Images are drawn in one colour, white or dark, so use a transparent background. To keep an image's own colours, return it from `image` with `.withRenderingMode(.alwaysOriginal)`.
- Any size works, as images are fitted without stretching. A square of 28 points is about right.

### What providers should know

- The code runs in SpringBoard, on the main thread, and also **while the device is locked**. Set `ASPRequiresUnlock` for anything that shows private information or changes something a stranger shouldn't. Only `perform` waits for it: `touchBegan`, `touchEnded`, `image` and `isOn` are still used while locked.
- Installing or removing a provider needs SpringBoard, PosterBoard and Settings to restart. The Makefile's `INSTALL_TARGET_PROCESSES` does all three.

## Needs a real device

In the order I'd check them:

1. **Can PosterBoard read the providers?** It can on RootHide, on a virtual iPhone running 27.3.1 (**Seen**). Rootful and rootless are still unknown. It's sandboxed, and its file exceptions cover `/Applications` but not `/Library` or `/var/jb` (checked in the 18.5 and 26.5 simulators). Many jailbreaks allow `/var/jb` for processes they load tweaks into, so it may just work. If not, SpringBoard can read the plists and images and pass them on, or libSandy can grant access. Only `ProviderResolver` would change.
2. **Do tweaks load into PosterBoard?** With ElleKit 1.2-3 on the same virtual iPhone, yes (**Seen**). After the first install there, SpringBoard needed a second restart before the tweak loaded.
3. **One of our buttons next to a real flashlight or camera.**
4. **`chronod`.** The editor stores an identity it has never heard of. Nothing went wrong in the simulator.
5. **The Action Button.** Whether Settings can read the providers, which is the same question as the first, and a real press.
6. **With a real passcode and Face ID**, especially `ASPRequiresUnlock`. Then Always-On, and haptics.

Also not tried: iOS 18.0 (all 6 methods are in its class list), iPad, searching in the picker, and a provider that crashes or won't load.

## Still to decide

1. **Names.** `ActionSupport`, the `ASP` prefix, the folder and the plist keys are hard to change once others use them.
2. **Where an action appears.** Every action is offered for the lock screen, Control Centre and the Action Button. A key could limit that.

## What's in this folder

| Folder | Contents |
|---|---|
| `ActionSupport` | The tweak, for SpringBoard, PosterBoard and Settings |
| `Headers` | The protocol developers use |
| `ExampleSwift`, `ExampleObjC` | The same example provider in each language, each with its own package |
| `Simulator` | Builds and runs it all in a simulator, without a jailbreak |

`ActionSupport` isn't linked to Apple's private frameworks. Its private classes are weak and found at run time in frameworks the process already has. That keeps CoverSheet out of PosterBoard, and avoids `ChronoServices.tbd` in the 26.5 SDK, which the linker rejects.

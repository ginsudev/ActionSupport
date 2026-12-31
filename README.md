# ActionSupport

Lets tweaks add their own actions to the lock screen, Control Centre and the Action Button, in Apple's own pickers. For iOS 18 and later.

**This is a prototype.** It works in iOS 18.5, 26.5 and 27.3 simulators, and on a RootHide virtual iPhone running 27.3.1. It hasn't been tried on a physical device.

<p>
  <img src="Screenshots/27.3-picker.png" width="240" alt="A tweak's actions in the lock screen control picker">
  <img src="Screenshots/27.3-toggle-on.png" width="240" alt="A tweak's toggle switched on, on the lock screen">
  <img src="Screenshots/27.3-control-centre.png" width="240" alt="Tweaks' actions in Control Centre, one of them switched on">
</p>

## Quick Start

Add ActionSupport's header and templates to [Theos](https://theos.dev), once:

```bash
git clone https://github.com/ginsudev/ActionSupport.git
cd ActionSupport
./install-to-theos.sh
```

Then make a project in your own folder, and choose `iphone/ActionSupportSwift` or `iphone/ActionSupportObjC`:

```bash
$THEOS/bin/nic.pl
```

It asks for the action's name, and lists it in `Resources/Info.plist`. For a project called My Tweak and an action called My Action:

```xml
<dict>
	<key>ASPIdentifier</key>
	<string>com.example.mytweak.myaction</string>
	<key>ASPTitle</key>
	<string>My Action</string>
	<key>ASPImageName</key>
	<string>Icon</string>
	<key>ASPClass</key>
	<string>MyTweakAction</string>
</dict>
```

Its class is in `Sources`. Put your code in `perform`:

```swift
import ActionSupportAPI

@objc(MyTweakAction)
final class MyTweakAction: NSObject, ASPAction {
    func perform() {
        // Runs when the user presses the button.
    }
}
```

Build it:

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
make package ROOTHIDE=1   # RootHide
```

Install ActionSupport and your package, and your action is in all three pickers. Replace the icon in `Resources` with [your own](docs/Icons.md).

### Adding to an existing tweak

Run `nic.pl` inside the tweak's folder instead. It adds the new project to the tweak's Makefile, so both end up in one package. Two things are left to do by hand:

- Add `com.ginsu.actionsupport (>= 0.1.0)` to `Depends` in the tweak's `control`.
- Add `SpringBoard PosterBoard Preferences` to `INSTALL_TARGET_PROCESSES` in the tweak's Makefile. New actions show up once those restart.

## Examples

[ExampleSwift](ExampleSwift) and [ExampleObjC](ExampleObjC) are the same complete project in each language, with three actions:

| Action | Shows |
|--------|-------|
| Say Hello | A button |
| Star | A toggle, with a second icon while it's on |
| Private Note | Asking for unlock, and an SF Symbol from code |

## Guides

| Guide | What it covers |
|-------|----------------|
| [Info.plist](docs/InfoPlist.md) | Every key, and translating titles. |
| [Buttons and toggles](docs/ButtonsAndToggles.md) | The class, and actions with an on and off state. |
| [Icons](docs/Icons.md) | Images in the bundle, SF Symbols and icons that change. |
| [Asking for unlock](docs/Unlocking.md) | Running an action only after Face ID or the passcode. |
| [Updating](docs/Updating.md) | Telling iOS when an action's state changes by itself. |
| [Where actions appear](docs/Placement.md) | The three places, and what runs an action in each. |
| [Troubleshooting](docs/Troubleshooting.md) | What to check when an action is missing or does nothing. |

[DESIGN.md](DESIGN.md) explains how it all works.

## Requirements

- iOS 18 or later
- [Theos](https://theos.dev), with the iOS 26.5 SDK in `$THEOS/sdks`
- A recent [Xcode](https://developer.apple.com/xcode/)

There's nothing to link to. The header has no code, and ActionSupport finds your bundle by its folder.

## Building ActionSupport

You'll also need `ldid` and [Shook](https://github.com/ginsudev/Shook).

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
make package ROOTHIDE=1   # RootHide
```

Run the same commands in `ExampleSwift` or `ExampleObjC` for an example.

To work on it in Xcode, run `make spm` and open `ActionSupport/Package.swift`. For an example, run it in that folder and open the `Package.swift` there.

To try it in a booted simulator:

```bash
Simulator/build.sh
Simulator/start.sh <simulator name>
```

## License

MIT. See [LICENSE](LICENSE).

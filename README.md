# ActionSupport

Lets tweaks add their own actions to the lock screen, Control Centre and the Action Button, in Apple's own pickers. For iOS 18 and later.

**This is a prototype.** It works in iOS 18.5, 26.5 and 27.3 simulators, and on a RootHide virtual iPhone running 27.3.1. It hasn't been tried on a physical device.

<p>
  <img src="Screenshots/27.3-picker.png" width="240" alt="A tweak's actions in the lock screen control picker">
  <img src="Screenshots/27.3-toggle-on.png" width="240" alt="A tweak's toggle switched on, on the lock screen">
  <img src="Screenshots/27.3-control-centre.png" width="240" alt="Tweaks' actions in Control Centre, one of them switched on">
</p>

## Quick Start

An action is a class, listed in a bundle's Info.plist. This one makes the phone vibrate.

```
MyActions/
├── Headers/ActionSupport/    Copied from this repo
├── Resources/Info.plist
├── Sources/BuzzAction.swift
├── Makefile
└── control
```

**1. List the action** in `Resources/Info.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleIdentifier</key>
	<string>com.example.myactions</string>
	<key>CFBundleDisplayName</key>
	<string>My Actions</string>
	<key>CFBundleExecutable</key>
	<string>MyActions</string>
	<key>CFBundlePackageType</key>
	<string>BNDL</string>
	<key>ASPActions</key>
	<array>
		<dict>
			<key>ASPIdentifier</key>
			<string>com.example.myactions.buzz</string>
			<key>ASPTitle</key>
			<string>Buzz</string>
			<key>ASPClass</key>
			<string>MyBuzzAction</string>
		</dict>
	</array>
</dict>
</plist>
```

**2. Write the class** in `Sources/BuzzAction.swift`. The name in `@objc` must match `ASPClass`.

```swift
import ActionSupportAPI
import AudioToolbox

@objc(MyBuzzAction)
final class BuzzAction: NSObject, ASPAction {
    func perform() {
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }
}
```

**3. Add a `Makefile`:**

```makefile
export ARCHS = arm64 arm64e
export TARGET = iphone:clang:26.5:18.0
INSTALL_TARGET_PROCESSES = SpringBoard PosterBoard Preferences

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = MyActions
MyActions_FILES = $(wildcard Sources/*.swift)
MyActions_SWIFTFLAGS = -IHeaders/ActionSupport
MyActions_INSTALL_PATH = /Library/ActionSupport/Actions

include $(THEOS_MAKE_PATH)/bundle.mk
```

**4. Depend on ActionSupport** in `control`:

```
Package: com.example.myactions
Name: My Actions
Version: 0.1.0
Architecture: iphoneos-arm
Description: Adds a Buzz action.
Maintainer: Me
Author: Me
Section: Tweaks
Depends: com.ginsu.actionsupport (>= 0.1.0)
```

**5. Build it:**

```bash
make package                                  # Rootful
make package THEOS_PACKAGE_SCHEME=rootless    # Rootless
```

Install ActionSupport and your package, and Buzz is in all three pickers. It has a puzzle piece for an icon until you [give it one](docs/Icons.md).

Using Objective-C, RootHide, or adding this to a tweak you already have? See [Packaging](docs/Packaging.md).

## Guides

| Guide | What it covers |
|-------|----------------|
| [Info.plist](docs/InfoPlist.md) | Every key, and translating titles. |
| [Buttons and toggles](docs/ButtonsAndToggles.md) | The class, and actions with an on and off state. |
| [Icons](docs/Icons.md) | Images in the bundle, SF Symbols and icons that change. |
| [Asking for unlock](docs/Unlocking.md) | Running an action only after Face ID or the passcode. |
| [Updating](docs/Updating.md) | Telling iOS when an action's state changes by itself. |
| [Where actions appear](docs/Placement.md) | The three places, and what runs an action in each. |
| [Packaging](docs/Packaging.md) | Makefiles, Objective-C, RootHide and existing tweaks. |
| [Troubleshooting](docs/Troubleshooting.md) | What to check when an action is missing or does nothing. |

There's also a complete example in [Swift](ExampleSwift) and [Objective-C](ExampleObjC). [DESIGN.md](DESIGN.md) explains how it all works.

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

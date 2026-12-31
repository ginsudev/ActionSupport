# Info.plist

Your bundle's Info.plist lists its actions. The pickers read only this file and the bundle's images, and never load your code.

## Example

```xml
<key>ASPActions</key>
<array>
	<dict>
		<key>ASPIdentifier</key>
		<string>com.example.myactions.star</string>
		<key>ASPTitle</key>
		<string>Star</string>
		<key>ASPClass</key>
		<string>MyStarAction</string>
		<key>ASPImageName</key>
		<string>Star</string>
		<key>ASPSelectedImageName</key>
		<string>StarFilled</string>
		<key>ASPToggle</key>
		<true/>
	</dict>
</array>
```

Add a `<dict>` for each action. They're shown in the same order. For a complete file with three actions, see [ExampleSwift](../ExampleSwift/Resources/Info.plist).

## Action keys

| Key | Type | Required | Description |
|-----|------|----------|-------------|
| `ASPIdentifier` | String | Yes | A unique name for the action |
| `ASPTitle` | String | Yes | The name people see |
| `ASPClass` | String | Yes | Objective-C name of the [class](ButtonsAndToggles.md) |
| `ASPImageName` | String | No | [Icon](Icons.md) in the bundle. A puzzle piece if missing |
| `ASPSelectedImageName` | String | No | Icon while a toggle is on. The same as `ASPImageName` if missing |
| `ASPToggle` | Boolean | No | The action has an [on and off state](ButtonsAndToggles.md#toggles) |
| `ASPRequiresUnlock` | Boolean | No | [Ask for Face ID or the passcode](Unlocking.md) first if the device is locked |

An action without all three required keys isn't listed.

## Bundle keys

| Key | Required | Description |
|-----|----------|-------------|
| `CFBundleIdentifier` | Yes | A unique name for the bundle |
| `CFBundleExecutable` | Yes | The bundle's binary, the same as `BUNDLE_NAME` in the Makefile |
| `CFBundleDisplayName` | No | Your section's name in the pickers. The identifier if missing |

> **Warning:** Never change `CFBundleIdentifier` or `ASPIdentifier` after a release. Both are saved with the user's choice, so their button would disappear.

## Translating titles

`ASPTitle` is looked up in the bundle's `Localizable.strings`. For French, add `Resources/fr.lproj/Localizable.strings`:

```
"Star" = "Étoile";
```

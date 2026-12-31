# ActionSupport

Lets tweaks add their own actions to the lock screen, Control Centre and the Action Button, in Apple's own pickers. For iOS 18 and later.

**This is a prototype.** It works in iOS 18.5, 26.5 and 27.3 simulators, and on a RootHide virtual iPhone running 27.3.1. It hasn't been tried on a physical device.

<p>
  <img src="Screenshots/27.3-picker.png" width="240" alt="A tweak's actions in the lock screen control picker">
  <img src="Screenshots/27.3-toggle-on.png" width="240" alt="A tweak's toggle switched on, on the lock screen">
  <img src="Screenshots/27.3-control-centre.png" width="240" alt="Tweaks' actions in Control Centre, one of them switched on">
  <img src="Screenshots/27.3-action-button.png" width="240" alt="Tweaks' actions in the Action Button's control picker, in Settings">
</p>

## Adding an action

Install a bundle in `/Library/ActionSupport/Actions` that lists its actions in Info.plist, with a class for each. There are complete examples in [Swift](ExampleSwift) and [Objective-C](ExampleObjC), and [DESIGN.md](DESIGN.md) explains the keys and how it all works.

## Building

You'll need [Theos](https://theos.dev), a recent Xcode, the iOS 26.5 SDK in `$THEOS/sdks`, `ldid` and [Shook](https://github.com/ginsudev/Shook).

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

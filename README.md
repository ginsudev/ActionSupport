# ActionSupport

Lets tweaks add their own quick actions to the lock screen, in Apple's own picker. For iOS 18 and later.

**This is a prototype.** It works in iOS 18.5, 26.5 and 27.3 simulators, and hasn't been tried on a device.

<p>
  <img src="Screenshots/27.3-picker.png" width="240" alt="A tweak's actions in the lock screen control picker">
  <img src="Screenshots/27.3-toggle-on.png" width="240" alt="A tweak's toggle switched on, on the lock screen">
  <img src="Screenshots/26.5-pressed.png" width="240" alt="A tweak's action running from the lock screen">
</p>

## Adding an action

Install a bundle in `/Library/ActionSupport/Actions` that lists its actions in Info.plist, with a class for each. [Example](Example) is a complete one, and [DESIGN.md](DESIGN.md) explains the keys and how it all works.

## Building

You'll need [Theos](https://theos.dev), a recent Xcode, the iOS 26.5 SDK in `$THEOS/sdks`, `ldid` and [Shook](https://github.com/ginsudev/Shook).

```bash
make package              # Rootful
make package ROOTLESS=1   # Rootless
```

Run the same commands in `Example` for the example.

To work on it in Xcode, run `make spm` and open `ActionSupport/Package.swift`. For the example, do the same in `Example`.

To try it in a booted simulator:

```bash
Simulator/build.sh
Simulator/start.sh <simulator name>
```

## License

MIT. See [LICENSE](LICENSE).

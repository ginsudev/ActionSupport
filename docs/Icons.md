# Icons

An icon can come from your bundle, your code or both.

| | Pickers and wallpaper editor | Lock screen, Control Centre and Action Button |
|---|---|---|
| `ASPImageName` in Info.plist | Yes | Yes |
| `image` in the class | No, your code isn't loaded there | Yes, and it's used first |

Always set `ASPImageName`. Without it, the pickers show a puzzle piece.

## From the bundle

Put the images in `Resources`:

```
Resources/
├── Star@2x.png
├── Star@3x.png
├── StarFilled@2x.png
└── StarFilled@3x.png
```

Then name them in Info.plist, without `@2x` or the extension:

```xml
<key>ASPImageName</key>
<string>Star</string>
<key>ASPSelectedImageName</key>
<string>StarFilled</string>
```

`ASPSelectedImageName` is only for toggles, and shows while they're on. These are the images in [ExampleSwift](../ExampleSwift/Resources).

- Use a transparent background. Icons are drawn in one colour, white or dark.
- 28 × 28 points is a good size, so 56 pixels for `@2x` and 84 for `@3x`. Other sizes are fitted without stretching.

## From code

Add `image` to the class. It can be any `UIImage`, including an SF Symbol:

```swift
var image: UIImage? {
    UIImage(systemName: isOn ? "star.fill" : "star")
}
```

```objc
- (UIImage *)image {
    return [UIImage systemImageNamed:self.isOn ? @"star.fill" : @"star"];
}
```

It's read again after `perform`. If it changes at any other time, [say so](Updating.md).

`image` replaces both images from the bundle. Return `nil` to use those instead.

## Keeping an image's colours

Only `image` can do this:

```swift
var image: UIImage? {
    UIImage(systemName: "heart.fill")?
        .withTintColor(.systemRed, renderingMode: .alwaysOriginal)
}
```

```objc
- (UIImage *)image {
    return [[UIImage systemImageNamed:@"heart.fill"]
        imageWithTintColor:UIColor.systemRedColor
             renderingMode:UIImageRenderingModeAlwaysOriginal];
}
```

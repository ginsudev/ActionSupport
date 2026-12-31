//
//  ActionSupport.swift
//  ActionSupport
//

import Foundation

// MARK: - Tweak

@objc(ActionSupportTweak)
@objcMembers
public final class ActionSupportTweak: NSObject {

    /// SpringBoard has the lock screen, Control Centre and its picker, and runs the actions. PosterBoard has the wallpaper
    /// editor and its picker.
    public static func setup() {
        switch Bundle.main.bundleIdentifier {
        case "com.apple.springboard":
            LockScreenHooks.activate()
            PickerHooks.activate()
            ControlInstanceHooks.activate()
            ControlDescriptorHooks.activate()
        case "com.apple.PosterBoard":
            PickerHooks.activate()
            ControlInstanceHooks.activate()
            ControlDescriptorHooks.activate()
        default:
            break
        }
    }
}

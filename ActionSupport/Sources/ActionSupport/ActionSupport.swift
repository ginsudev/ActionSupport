//
//  ActionSupport.swift
//  ActionSupport
//

import Foundation

// MARK: - Tweak

@objc(ActionSupportTweak)
@objcMembers
public final class ActionSupportTweak: NSObject {

    /// SpringBoard shows the button and runs the action. PosterBoard shows the wallpaper editor and its picker.
    public static func setup() {
        switch Bundle.main.bundleIdentifier {
        case "com.apple.springboard":
            LockScreenHooks.activate()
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

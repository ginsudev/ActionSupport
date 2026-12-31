//
//  LiveActionResolver.swift
//  ActionSupport
//

import ActionSupportC

/// Loads the provider's code for a control that can be pressed. Pickers and the wallpaper editor only need the images from
/// Info.plist, so they get nil and never load it.
enum LiveActionResolver {
    static func resolve(_ action: ActionDescription, for identity: CHSControlInstanceIdentity) -> LiveAction? {
        guard Bundle.main.bundleIdentifier == "com.apple.springboard", identity.contentType == .live else { return nil }
        return ActionInstanceResolver.resolve(action).map { LiveAction(info: action, action: $0) }
    }
}

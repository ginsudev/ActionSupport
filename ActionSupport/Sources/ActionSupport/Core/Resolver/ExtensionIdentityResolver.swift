//
//  ExtensionIdentityResolver.swift
//  ActionSupport
//

import ActionSupportC

/// The made-up extension that a provider's actions are saved under.
enum ExtensionIdentityResolver {
    static func resolve(_ providerIdentifier: String) -> CHSExtensionIdentity {
        CHSExtensionIdentity(
            extensionBundleIdentifier: providerIdentifier,
            containerBundleIdentifier: ActionResolver.containerIdentifier,
            deviceIdentifier: nil
        )
    }
}

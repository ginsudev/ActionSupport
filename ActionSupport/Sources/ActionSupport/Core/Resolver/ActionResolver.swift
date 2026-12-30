//
//  ActionResolver.swift
//  ActionSupport
//

import ActionSupportC

/// Matches a saved control to an installed action.
enum ActionResolver {
    /// Saved with our controls as the app they belong to. No such app exists, so without ActionSupport iOS looks for it,
    /// finds nothing and drops the control by itself.
    static let containerIdentifier = "com.ginsu.actionsupport"

    static func resolve(_ control: CHSControlIdentity?) -> ActionDescription? {
        guard let control, control.extensionIdentity.containerBundleIdentifier == containerIdentifier else { return nil }
        return ProviderResolver.resolve()
            .first { $0.identifier == control.extensionIdentity.extensionBundleIdentifier }?
            .actions.first { $0.identifier == control.kind }
    }
}

//
//  DescriptorResolver.swift
//  ActionSupport
//

import ActionSupportC

/// Describes an action as if a control extension offered it.
enum DescriptorResolver {
    static func resolve(_ action: ActionDescription) -> CHSControlDescriptor {
        let descriptor = CHSMutableControlDescriptor(
            extensionIdentity: ExtensionIdentityResolver.resolve(action.providerIdentifier),
            kind: action.identifier,
            controlType: action.isToggle ? .toggle : .button,
            intentType: nil
        )
        descriptor.displayName = action.title
        return descriptor
    }
}

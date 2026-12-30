//
//  ExtensionResolver.swift
//  ActionSupport
//

import ActionSupportC

/// Describes each provider as if it were a control extension.
enum ExtensionResolver {
    static func resolve() -> [CHSWidgetExtension] {
        ProviderResolver.resolve().map {
            let `extension` = CHSMutableWidgetExtension()
            `extension`.identity = ExtensionIdentityResolver.resolve($0.identifier)
            `extension`.localizedDisplayName = $0.name
            `extension`.orderedControlDescriptors = $0.actions.map(DescriptorResolver.resolve)
            return `extension`
        }
    }
}

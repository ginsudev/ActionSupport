//
//  ExtensionResolver.swift
//  ActionSupport
//

import ActionSupportC

/// Describes each provider as if it were a control extension.
enum ExtensionResolver {
    private static let extensions: [CHSWidgetExtension] = ProviderResolver.resolve().map {
        let `extension` = CHSMutableWidgetExtension()
        `extension`.identity = ExtensionIdentityResolver.resolve($0.identifier)
        `extension`.localizedDisplayName = $0.name
        `extension`.orderedControlDescriptors = $0.actions.map(DescriptorResolver.resolve)
        return `extension`
    }

    static func resolve() -> [CHSWidgetExtension] { extensions }
}

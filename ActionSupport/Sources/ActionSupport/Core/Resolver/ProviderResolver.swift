//
//  ProviderResolver.swift
//  ActionSupport
//

import Foundation

/// Finds the installed provider bundles.
enum ProviderResolver {
    private static let providers: [ActionProvider] = {
        let folder = URL(fileURLWithPath: JailbreakPathResolver.resolve("/Library/ActionSupport/Actions"), isDirectory: true)
        let contents = try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        return (contents ?? [])
            .filter { $0.pathExtension == "bundle" }
            .compactMap { Bundle(url: $0).flatMap(ActionProvider.init) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }()

    static func resolve() -> [ActionProvider] { providers }
}

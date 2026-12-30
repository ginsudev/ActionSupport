//
//  ActionDescription.swift
//  ActionSupport
//

import Foundation

/// An action as its bundle's Info.plist describes it. Reading one never loads the provider's code.
struct ActionDescription {
    let identifier: String
    let title: String
    let symbolName: String
    let selectedSymbolName: String?
    let isToggle: Bool
    let requiresUnlock: Bool
    let className: String
    let providerIdentifier: String
    let bundle: Bundle

    init?(_ info: [String: Any], providerIdentifier: String, bundle: Bundle) {
        guard let identifier = info["ASPIdentifier"] as? String,
              let title = info["ASPTitle"] as? String,
              let className = info["ASPClass"] as? String
        else { return nil }
        self.identifier = identifier
        self.title = bundle.localizedString(forKey: title, value: title, table: nil)
        self.symbolName = info["ASPSymbolName"] as? String ?? "puzzlepiece.extension.fill"
        self.selectedSymbolName = info["ASPSelectedSymbolName"] as? String
        self.isToggle = info["ASPToggle"] as? Bool ?? false
        self.requiresUnlock = info["ASPRequiresUnlock"] as? Bool ?? false
        self.className = className
        self.providerIdentifier = providerIdentifier
        self.bundle = bundle
    }
}

/// A provider's bundle, which is one section in the picker.
struct ActionProvider {
    let identifier: String
    let name: String
    let actions: [ActionDescription]

    init?(_ bundle: Bundle) {
        guard let identifier = bundle.bundleIdentifier else { return nil }
        let info = bundle.object(forInfoDictionaryKey: "ASPActions") as? [[String: Any]] ?? []
        self.identifier = identifier
        self.name = bundle.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? identifier
        self.actions = info.compactMap { ActionDescription($0, providerIdentifier: identifier, bundle: bundle) }
        if actions.isEmpty { return nil }
    }
}

//
//  PickerSectionResolver.swift
//  ActionSupport
//

import ActionSupportC
import UIKit

/// Describes a provider the way the picker expects.
enum PickerSectionResolver {
    static func resolve(_ provider: ActionProvider) -> SBHApplicationWidgetCollection {
        let items = provider.actions.map {
            let item = CCUIControlIconElement(
                kind: $0.identifier,
                controlType: $0.isToggle ? .toggle : .button,
                extensionBundleIdentifier: provider.identifier,
                containerBundleIdentifier: ActionResolver.containerIdentifier
            )
            item.displayName = $0.title
            return item
        }
        return SBHApplicationWidgetCollection(
            customImage: UIImage(systemName: "puzzlepiece.extension.fill")!,
            iconBackgroundColor: .systemIndigo,
            displayName: provider.name,
            galleryItems: items,
            vendorName: nil,
            uniqueIdentifier: provider.identifier
        )
    }
}

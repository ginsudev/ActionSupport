//
//  ActionImageResolver.swift
//  ActionSupport
//

import UIKit

/// Finds an action's image, falling back to a puzzle piece.
enum ActionImageResolver {
    /// `live` is the image from the provider's code, which only the lock screen and Control Centre have.
    static func resolve(_ action: ActionDescription, live: UIImage? = nil, isOn: Bool = false) -> UIImage? {
        let image = live
            ?? (isOn ? named(action.selectedImageName, in: action.bundle) : nil)
            ?? named(action.imageName, in: action.bundle)
            ?? UIImage(systemName: "puzzlepiece.extension.fill")
        // One colour unless the provider asked otherwise. Symbols already are.
        return image?.renderingMode == .automatic ? image?.withRenderingMode(.alwaysTemplate) : image
    }

    private static func named(_ name: String?, in bundle: Bundle) -> UIImage? {
        name.flatMap { UIImage(named: $0, in: bundle, compatibleWith: nil) }
    }
}

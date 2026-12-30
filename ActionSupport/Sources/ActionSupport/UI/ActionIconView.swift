//
//  ActionIconView.swift
//  ActionSupport
//

import ActionSupportC
import UIKit

/// The symbol for an action in the picker and the wallpaper editor. iOS sets the font to size it.
@objc(ASPActionIconView)
final class ActionIconView: CHUISControlIconView {
    private let imageView = UIImageView()

    init(symbolName: String) {
        super.init(frame: .zero)
        imageView.image = UIImage(systemName: symbolName)
        imageView.contentMode = .center
        imageView.tintColor = .white
        addSubview(imageView)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    override var font: UIFont? {
        didSet { imageView.preferredSymbolConfiguration = font.map { UIImage.SymbolConfiguration(font: $0, scale: .large) } }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        imageView.frame = bounds
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize { imageView.sizeThatFits(size) }
}

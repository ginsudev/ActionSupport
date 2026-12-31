//
//  ActionIconView.swift
//  ActionSupport
//

import ActionSupportC
import UIKit

/// An action's icon, in the pickers, the wallpaper editor, the lock screen, Control Centre and the Action Button's
/// preview. iOS sets the font to size it.
@objc(ASPActionIconView)
final class ActionIconView: CHUISControlIconView {
    /// How big other images are next to the font, to match SF Symbols.
    private static let imageScale: CGFloat = 1.5

    private let imageView = UIImageView()

    init(image: UIImage?) {
        super.init(frame: .zero)
        imageView.contentMode = .scaleAspectFit
        addSubview(imageView)
        show(image, isDark: false)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError() }

    func show(_ image: UIImage?, isDark: Bool) {
        imageView.image = image
        imageView.tintColor = isDark ? .darkText : .white
        setNeedsLayout()
    }

    override var font: UIFont? {
        didSet {
            imageView.preferredSymbolConfiguration = font.map { UIImage.SymbolConfiguration(font: $0, scale: .large) }
            setNeedsLayout()
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        imageView.bounds.size = sizeThatFits(bounds.size)
        imageView.center = CGPoint(x: bounds.midX, y: bounds.midY)
    }

    /// Symbols size themselves. Other images are fitted into a square, keeping their shape.
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        guard let image = imageView.image, !image.isSymbolImage, let font else { return imageView.sizeThatFits(size) }
        let scale = font.pointSize * Self.imageScale / max(image.size.width, image.size.height, 1)
        return CGSize(width: image.size.width * scale, height: image.size.height * scale)
    }
}

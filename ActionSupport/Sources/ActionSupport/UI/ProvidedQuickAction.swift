//
//  ProvidedQuickAction.swift
//  ActionSupport
//

import ActionSupportAPI
import ActionSupportC
import UIKit

/// The lock screen button for a provider's action.
@objc(ASPProvidedQuickAction)
final class ProvidedQuickAction: CSQuickAction {
    private let info: ActionDescription
    private let action: ASPAction
    private var observer: NSObjectProtocol?

    init(info: ActionDescription, action: ASPAction) {
        self.info = info
        self.action = action
        super.init()
        observer = NotificationCenter.default.addObserver(
            forName: Notification.Name(ASPActionDidChangeNotification), object: nil, queue: .main
        ) { [weak self] in
            guard let self, $0.object as? String == self.info.identifier else { return }
            self.refresh()
        }
    }

    deinit {
        observer.map(NotificationCenter.default.removeObserver)
    }

    override var symbolName: String? { (action.symbolName ?? nil) ?? info.symbolName }
    override var selectedSymbolName: String? { info.selectedSymbolName ?? symbolName }
    override var actionIdentifier: String? { info.identifier }
    override var statisticsIdentifier: String? { info.identifier }
    override var accessibilityIdentifier: String? { info.identifier }

    override var supportsSelection: Bool { info.isToggle }
    override var isSelected: Bool {
        get { info.isToggle && action.isOn ?? false }
        set {}
    }

    override func touchBegan() { action.touchBegan?() }
    override func touchEnded() { action.touchEnded?() }

    override func fireAction() {
        guard info.requiresUnlock, DeviceLockResolver.resolve() else { return perform() }
        UnlockDeviceUseCase()() { unlocked in
            if unlocked { self.perform() } else { self.refresh() }
        }
    }

    private func perform() {
        action.perform()
        refresh()
    }

    private func refresh() {
        delegate?.setGlyphViewFor?(self)
        delegate?.isSelectedDidChange?(for: self)
        // The new symbol only gets its real size once it's laid out, so its button needs a second pass.
        guard let button = delegate as? UIView else { return }
        button.layoutIfNeeded()
        button.setNeedsLayout()
    }
}

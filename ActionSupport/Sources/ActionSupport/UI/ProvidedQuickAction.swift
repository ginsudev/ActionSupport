//
//  ProvidedQuickAction.swift
//  ActionSupport
//

import ActionSupportAPI
import ActionSupportC
import UIKit

/// The lock screen button for a provider's action. iOS draws it with the control's icon view, as it does for Apple's.
@objc(ASPProvidedQuickAction)
final class ProvidedQuickAction: CSSystemQuickAction {
    private let info: ActionDescription
    private let action: ASPAction
    private let icon: ActionIconView
    private var observer: NSObjectProtocol?

    init(info: ActionDescription, action: ASPAction, control: CHSControlIdentity) {
        let instance = ProvidedButtonInstance(action: info, identity: CHSControlInstanceIdentity(
            control: control,
            contentType: 0,
            hostIdentifier: ActionResolver.containerIdentifier,
            configurationIdentifier: info.identifier
        ))
        self.info = info
        self.action = action
        self.icon = instance.icon
        super.init(quickActionControlIdentity: control, instance: instance, delegate: nil)
        updateIcon()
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

    override var actionIdentifier: String? { info.identifier }
    override var statisticsIdentifier: String? { info.identifier }
    override var accessibilityIdentifier: String? { info.identifier }

    // iOS reads these from the control's extension, which ours doesn't have.
    override var allowsInteraction: Bool { true }
    override var appearance: Int { 0 }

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
        updateIcon()
        delegate?.isSelectedDidChange?(for: self)
    }

    private func updateIcon() {
        icon.show(ActionImageResolver.resolve(info, live: action.image ?? nil, isOn: isSelected), isOn: isSelected)
    }
}

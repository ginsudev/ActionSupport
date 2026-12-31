//
//  ProvidedQuickAction.swift
//  ActionSupport
//

import ActionSupportC

/// The lock screen button for a provider's action. iOS draws it with the control's icon view, as it does for Apple's.
@objc(ASPProvidedQuickAction)
final class ProvidedQuickAction: CSSystemQuickAction {
    private let live: LiveAction

    init(live: LiveAction, control: CHSControlIdentity, identity: CHSControlInstanceIdentity) {
        self.live = live
        let instance = ProvidedButtonInstance(action: live.info, identity: identity)
        super.init(quickActionControlIdentity: control, instance: instance, delegate: nil)
        live.onChange = { [weak self] in
            guard let self else { return }
            self.delegate?.isSelectedDidChange?(for: self)
        }
    }

    override var actionIdentifier: String? { live.info.identifier }
    override var statisticsIdentifier: String? { live.info.identifier }
    override var accessibilityIdentifier: String? { live.info.identifier }

    // iOS reads these from the control's extension, which ours doesn't have.
    override var allowsInteraction: Bool { true }
    override var appearance: Int { 0 }

    override var supportsSelection: Bool { live.info.isToggle }
    override var isSelected: Bool {
        get { live.isOn }
        set {}
    }

    override func touchBegan() { live.touchBegan() }
    override func touchEnded() { live.touchEnded() }
    override func fireAction() { live.run() }
}

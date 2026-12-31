//
//  ProvidedControlInstance.swift
//  ActionSupport
//

import ActionSupportC

// A provider's action, wherever iOS draws a control. iOS would ask the control's extension for its title, icon and state.
// Ours doesn't exist, so these fill them in instead. Apple has separate classes for buttons and toggles, so `ProvidedControl`
// has the parts they share.

@objc(ASPProvidedButtonInstance)
final class ProvidedButtonInstance: CHUISControlInstanceButton {
    private let provided: ProvidedControl
    private lazy var liveViewModel = CHUISControlButtonViewModel(iconView: provided.icon)

    init(action: ActionDescription, identity: CHSControlInstanceIdentity) {
        provided = ProvidedControl(action: action, identity: identity)
        super.init(instanceIdentity: identity)
        provided.connect(self)
    }

    override var iconView: CHUISControlIconView? { provided.icon }
    override var viewModel: ASPControlViewModel? { provided.live == nil ? super.viewModel : liveViewModel }

    override func activate() { provided.fill(viewModel) }
    override func performAction(_ completion: ((Error?) -> Void)?) { provided.run(completion) }

    override func registerObserver(_ observer: CHUISControlInstanceObserver) {
        super.registerObserver(observer)
        provided.observers.add(observer)
    }

    override func unregisterObserver(_ observer: CHUISControlInstanceObserver) {
        super.unregisterObserver(observer)
        provided.observers.remove(observer)
    }
}

@objc(ASPProvidedToggleInstance)
final class ProvidedToggleInstance: CHUISControlInstanceToggle {
    private let provided: ProvidedControl
    private lazy var liveViewModel = CHUISControlToggleViewModel(iconView: provided.icon)

    init(action: ActionDescription, identity: CHSControlInstanceIdentity) {
        provided = ProvidedControl(action: action, identity: identity)
        super.init(instanceIdentity: identity)
        provided.connect(self) { [weak self] isOn in self?.liveViewModel.state = isOn }
    }

    override var iconView: CHUISControlIconView? { provided.icon }
    override var viewModel: ASPControlViewModel? { provided.live == nil ? super.viewModel : liveViewModel }

    override func activate() { provided.fill(viewModel) }
    override func performAction(_ completion: ((Error?) -> Void)?) { provided.run(completion) }

    override func registerObserver(_ observer: CHUISControlInstanceObserver) {
        super.registerObserver(observer)
        provided.observers.add(observer)
    }

    override func unregisterObserver(_ observer: CHUISControlInstanceObserver) {
        super.unregisterObserver(observer)
        provided.observers.remove(observer)
    }
}

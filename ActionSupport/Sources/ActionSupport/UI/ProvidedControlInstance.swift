//
//  ProvidedControlInstance.swift
//  ActionSupport
//

import ActionSupportC

// A provider's action in the picker and the editor. iOS would ask the control's extension for its title and icon in
// `activate`. Ours doesn't exist, so these fill them in instead. Only the picker has a view model. The editor just takes
// the icon.

@objc(ASPProvidedButtonInstance)
final class ProvidedButtonInstance: CHUISControlInstanceButton {
    private let action: ActionDescription
    private let icon: ActionIconView

    init(action: ActionDescription, identity: CHSControlInstanceIdentity) {
        self.action = action
        self.icon = ActionIconView(symbolName: action.symbolName)
        super.init(instanceIdentity: identity)
    }

    override var iconView: CHUISControlIconView? { icon }

    override func activate() {
        viewModel?.title = action.title
        viewModel?.iconView = icon
    }
}

@objc(ASPProvidedToggleInstance)
final class ProvidedToggleInstance: CHUISControlInstanceToggle {
    private let action: ActionDescription
    private let icon: ActionIconView

    init(action: ActionDescription, identity: CHSControlInstanceIdentity) {
        self.action = action
        self.icon = ActionIconView(symbolName: action.symbolName)
        super.init(instanceIdentity: identity)
    }

    override var iconView: CHUISControlIconView? { icon }

    override func activate() {
        viewModel?.title = action.title
        viewModel?.iconView = icon
    }
}

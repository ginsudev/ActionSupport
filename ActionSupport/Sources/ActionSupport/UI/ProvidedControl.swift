//
//  ProvidedControl.swift
//  ActionSupport
//

import ActionSupportC

/// What our button and toggle have in common.
final class ProvidedControl {
    let icon: ActionIconView
    /// Nil in the pickers and the wallpaper editor, or if the provider's code won't load.
    let live: LiveAction?
    /// iOS keeps its own list of these, but it's private.
    let observers = NSHashTable<CHUISControlInstanceObserver>.weakObjects()

    private let action: ActionDescription
    private let isOnActionButton: Bool

    init(action: ActionDescription, identity: CHSControlInstanceIdentity) {
        self.action = action
        isOnActionButton = identity.hostIdentifier == "com.apple.springboard.Action-Button"
        live = LiveActionResolver.resolve(action, for: identity)
        icon = ActionIconView(image: ActionImageResolver.resolve(action))
    }

    /// Shows the action's current state, and again whenever it changes. A toggle's button turns white while it's on, so the
    /// icon turns dark. The Action Button's preview stays black.
    func connect(_ instance: CHUISControlInstance, update: @escaping (_ isOn: Bool) -> Void = { _ in }) {
        guard let live else { return }
        let show = { [icon, isOnActionButton, unowned live] in
            icon.show(live.image, isDark: live.isOn && !isOnActionButton)
            update(live.isOn)
        }
        show()
        live.onChange = { [weak self, weak instance] in
            show()
            guard let self, let instance else { return }
            self.observers.allObjects.forEach { $0.controlInstanceViewModelDidChange?(instance) }
        }
    }

    func fill(_ viewModel: ASPControlViewModel?) {
        viewModel?.title = action.title
        viewModel?.iconView = icon
    }

    func run(_ completion: ((Error?) -> Void)?) {
        guard let live else { completion?(nil); return }
        live.run { completion?(nil) }
    }
}

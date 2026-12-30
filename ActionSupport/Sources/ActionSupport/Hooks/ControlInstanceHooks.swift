//
//  ControlInstanceHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Shook

/// Draws our actions in the picker and the editor.
@HookGroup
final class ControlInstanceHooks {

    @ClassHook("CHUISControlInstance", type: CHUISControlInstance.self)
    final class CHUISControlInstance_Hook {

        /// iOS asks the control's extension for its title and icon here. Ours doesn't exist, so fill them in instead.
        @Hook("activate")
        func activate() {
            guard let action = ActionResolver.resolve(target.control) else { return orig.activate() }
            // Only the picker has a view model. The editor just takes the icon.
            target.viewModel?.title = action.title
            target.viewModel?.iconView = target.iconView
        }
    }

    @ClassHook("CHUISControlInstanceButton", type: CHUISControlInstance.self)
    final class CHUISControlInstanceButton_Hook {
        @Property var icon: ActionIconView? = nil

        @Hook("iconView")
        func iconView() -> AnyObject? {
            guard let action = ActionResolver.resolve(target.control) else { return orig.iconView() }
            if icon == nil { icon = ActionIconView(symbolName: action.symbolName) }
            return icon
        }
    }

    @ClassHook("CHUISControlInstanceToggle", type: CHUISControlInstance.self)
    final class CHUISControlInstanceToggle_Hook {
        @Property var icon: ActionIconView? = nil

        @Hook("iconView")
        func iconView() -> AnyObject? {
            guard let action = ActionResolver.resolve(target.control) else { return orig.iconView() }
            if icon == nil { icon = ActionIconView(symbolName: action.symbolName) }
            return icon
        }
    }
}

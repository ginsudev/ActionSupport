//
//  ControlInstanceHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Shook
import UIKit

/// Draws our actions in the picker and the editor. iOS would ask the control's extension, and ours doesn't exist.
@HookGroup
final class ControlInstanceHooks {

    @ClassHook("CHUISControlInstance", type: CHUISControlInstance.self)
    final class CHUISControlInstance_Hook {

        @Hook("activate")
        func activate() {
            guard ActionResolver.resolve(target.control) == nil else { return }
            orig.activate()
        }
    }

    @ClassHook("CHUISControlInstanceButton", type: CHUISControlInstance.self)
    final class CHUISControlInstanceButton_Hook {
        @Property var model: CHUISControlButtonViewModel? = nil

        @Hook("viewModel")
        func viewModel() -> AnyObject? {
            if let model { return model }
            guard let action = ActionResolver.resolve(target.control) else { return orig.viewModel() }
            let model = CHUISControlButtonViewModel(iconView: ActionIconView(symbolName: action.symbolName))
            model.title = action.title
            self.model = model
            return model
        }

        @Hook("iconView")
        func iconView() -> AnyObject? {
            guard ActionResolver.resolve(target.control) != nil else { return orig.iconView() }
            return viewModel()?.value(forKey: "iconView") as AnyObject?
        }

        @Hook("title")
        func title() -> NSString? {
            guard let action = ActionResolver.resolve(target.control) else { return orig.title() }
            return action.title as NSString
        }
    }

    @ClassHook("CHUISControlInstanceToggle", type: CHUISControlInstance.self)
    final class CHUISControlInstanceToggle_Hook {
        @Property var model: CHUISControlToggleViewModel? = nil

        @Hook("viewModel")
        func viewModel() -> AnyObject? {
            if let model { return model }
            guard let action = ActionResolver.resolve(target.control) else { return orig.viewModel() }
            let model = CHUISControlToggleViewModel(iconView: ActionIconView(symbolName: action.symbolName))
            model.title = action.title
            self.model = model
            return model
        }

        @Hook("iconView")
        func iconView() -> AnyObject? {
            guard ActionResolver.resolve(target.control) != nil else { return orig.iconView() }
            return viewModel()?.value(forKey: "iconView") as AnyObject?
        }

        @Hook("title")
        func title() -> NSString? {
            guard let action = ActionResolver.resolve(target.control) else { return orig.title() }
            return action.title as NSString
        }
    }
}

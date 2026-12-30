//
//  LockScreenHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Shook

/// Turns a saved choice into the provider's button. Without a provider, iOS handles it and shows no button.
@HookGroup
final class LockScreenHooks {

    @ClassHook("CSQuickActionsViewController", type: UIViewController.self)
    final class CSQuickActionsViewController_Hook {

        @Hook("_quickActionForConfiguration:")
        func quickAction(_ configuration: AnyObject?) -> AnyObject? {
            guard let control = configuration as? CSQuickActionSystemControl,
                  let info = ActionResolver.resolve(control.controlIdentity),
                  let action = ActionInstanceResolver.resolve(info)
            else { return orig.quickAction(configuration) }
            return ProvidedQuickAction(info: info, action: action)
        }
    }
}

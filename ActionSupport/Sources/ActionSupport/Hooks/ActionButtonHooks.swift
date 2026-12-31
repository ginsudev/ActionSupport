//
//  ActionButtonHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Shook

/// Lets the Action Button run our actions. iOS refuses if the app a control belongs to isn't installed, and ours doesn't exist.
@HookGroup
final class ActionButtonHooks {

    @ClassHook("SBSystemAction", type: NSObject.self)
    final class SBSystemAction_Hook {

        @Hook("hostBundleRequiresValidation")
        func requiresValidation() -> Bool {
            let control = (target as? SBSystemAction)?.controlIdentity
            return ActionResolver.resolve(control) == nil && orig.requiresValidation()
        }
    }
}

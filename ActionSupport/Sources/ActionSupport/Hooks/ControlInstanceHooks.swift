//
//  ControlInstanceHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Shook

/// Draws our actions in the picker and the editor, by returning our own object when iOS creates one of our controls.
@HookGroup
final class ControlInstanceHooks {

    @ClassHook("CHUISControlInstanceFactory", type: NSObject.Type.self)
    final class CHUISControlInstanceFactory_Hook {

        @Hook("instanceOfType:instanceIdentity:")
        func instance(_ type: CHSControlType, _ identity: CHSControlInstanceIdentity?) -> AnyObject? {
            guard let identity, let action = ActionResolver.resolve(identity.control) else {
                return orig.instance(type, identity)
            }
            return type == .toggle
                ? ProvidedToggleInstance(action: action, identity: identity)
                : ProvidedButtonInstance(action: action, identity: identity)
        }
    }
}

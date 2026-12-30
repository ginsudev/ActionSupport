//
//  ControlInstanceHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Foundation

/// Draws our actions in the picker and the editor, by returning our own object when iOS creates one of our controls.
/// Shook can't hook class methods, so this one is written by hand.
enum ControlInstanceHooks {
    private typealias Original = @convention(c) (AnyClass, Selector, CHSControlType, CHSControlInstanceIdentity?) -> AnyObject?
    private typealias Replacement = @convention(block) (AnyClass, CHSControlType, CHSControlInstanceIdentity?) -> AnyObject?

    nonisolated(unsafe) private static var original: IMP?

    static func activate() {
        guard let factory = NSClassFromString("CHUISControlInstanceFactory") else { return }
        let selector = NSSelectorFromString("instanceOfType:instanceIdentity:")
        let replacement: Replacement = { factory, type, identity in
            if let identity, let action = ActionResolver.resolve(identity.control) {
                return type == .toggle
                    ? ProvidedToggleInstance(action: action, identity: identity)
                    : ProvidedButtonInstance(action: action, identity: identity)
            }
            return unsafeBitCast(original, to: Original.self)(factory, selector, type, identity)
        }
        // A class method belongs to the class's own class.
        MSHookMessageEx(object_getClass(factory), selector, imp_implementationWithBlock(replacement), &original)
    }
}

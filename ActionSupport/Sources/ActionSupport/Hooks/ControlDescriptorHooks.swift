//
//  ControlDescriptorHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Shook

/// Tells iOS that our controls exist. Without this, the editor and the lock screen both drop them.
@HookGroup
final class ControlDescriptorHooks {

    @ClassHook("CHSWidgetExtensionProvider", type: NSObject.self)
    final class CHSWidgetExtensionProvider_Hook {

        @Hook("controlDescriptorForControl:")
        func descriptor(_ control: CHSControlIdentity?) -> AnyObject? {
            guard let action = ActionResolver.resolve(control) else { return orig.descriptor(control) }
            return DescriptorResolver.resolve(action)
        }
    }
}

//
//  PickerHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Shook
import UIKit

/// Adds a section for each provider to the picker, and tells it what each action is.
@HookGroup
final class PickerHooks {

    @ClassHook("ControlCenterUIServices.ControlsGalleryManager", type: NSObject.self)
    final class ControlsGalleryManager_Hook {

        @Hook("customApplicationWidgetCollectionsForAddWidgetSheetConfigurationManager:")
        func collections(_ manager: AnyObject?) -> NSArray? {
            let sections = ProviderResolver.resolve().map(PickerSectionResolver.resolve)
            return (orig.collections(manager) as? [Any] ?? []) + sections as NSArray
        }
    }

    /// iOS only draws a control, and only keeps it chosen, if an installed extension offers it.
    @ClassHook("CHSWidgetExtensionProvider", type: NSObject.self)
    final class CHSWidgetExtensionProvider_Hook {

        @Hook("extensions")
        func extensions() -> NSSet? {
            (orig.extensions() ?? []).addingObjects(from: ExtensionResolver.resolve()) as NSSet
        }

        @Hook("controlDescriptorForControl:")
        func descriptor(_ control: CHSControlIdentity?) -> AnyObject? {
            guard let action = ActionResolver.resolve(control) else { return orig.descriptor(control) }
            return DescriptorResolver.resolve(action)
        }
    }
}

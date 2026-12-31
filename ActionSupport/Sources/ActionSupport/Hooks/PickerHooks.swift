//
//  PickerHooks.swift
//  ActionSupport
//

import ActionSupportC
import CydiaSubstrate
import Shook
import UIKit

/// Adds a section for each provider to the lock screen's, Control Centre's and the Action Button's pickers.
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

    /// iOS only draws a control in the picker if an installed extension offers it.
    @ClassHook("CHSWidgetExtensionProvider", type: NSObject.self)
    final class CHSWidgetExtensionProvider_Hook {

        @Hook("extensions")
        func extensions() -> NSSet? {
            (orig.extensions() ?? []).addingObjects(from: ExtensionResolver.resolve()) as NSSet
        }
    }
}

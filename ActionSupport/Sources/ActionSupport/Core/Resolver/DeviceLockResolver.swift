//
//  DeviceLockResolver.swift
//  ActionSupport
//

import ActionSupportC

/// Whether the device needs a passcode, Face ID or Touch ID. If iOS can't say, it counts as locked.
enum DeviceLockResolver {
    static func resolve() -> Bool {
        let application = unsafeBitCast(UIApplication.shared, to: ASPSpringBoardApplication.self)
        guard let controller = application.authenticationController?() ?? nil else { return true }
        return controller.hasPasscodeSet() && !controller.isAuthenticated()
    }
}

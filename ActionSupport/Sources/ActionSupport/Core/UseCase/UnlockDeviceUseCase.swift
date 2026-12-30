//
//  UnlockDeviceUseCase.swift
//  ActionSupport
//

import ActionSupportC

/// Asks the user to unlock the device, then says on the main queue whether they did.
struct UnlockDeviceUseCase {
    func callAsFunction(_ completion: @escaping (Bool) -> Void) {
        guard NSClassFromString("SBSLockScreenService") != nil else {
            NSLog("[ActionSupport] Couldn't ask to unlock")
            return completion(false)
        }
        let service = SBSLockScreenService()
        service.requestPasscodeUnlockUI(options: nil) { unlocked in
            DispatchQueue.main.async {
                service.invalidate()
                completion(unlocked)
            }
        }
    }
}

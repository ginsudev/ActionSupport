//
//  LiveAction.swift
//  ActionSupport
//

import ActionSupportAPI
import UIKit

/// A provider's action as shown in one place in SpringBoard. The same action can be on the lock screen and in Control Centre,
/// so running it posts the same notification that providers do, and each place updates itself.
final class LiveAction {
    let info: ActionDescription
    /// Called after `isOn` or `image` may have changed.
    var onChange: () -> Void = {}

    private let action: ASPAction
    private var observer: NSObjectProtocol?

    init(info: ActionDescription, action: ASPAction) {
        self.info = info
        self.action = action
        observer = NotificationCenter.default.addObserver(
            forName: Notification.Name(ASPActionDidChangeNotification), object: nil, queue: .main
        ) { [weak self] in
            guard let self, $0.object as? String == self.info.identifier else { return }
            self.onChange()
        }
    }

    deinit {
        observer.map(NotificationCenter.default.removeObserver)
    }

    var isOn: Bool { info.isToggle && action.isOn ?? false }
    var image: UIImage? { ActionImageResolver.resolve(info, live: action.image ?? nil, isOn: isOn) }

    func touchBegan() { action.touchBegan?() }
    func touchEnded() { action.touchEnded?() }

    /// Asks for the passcode first if the action needs it. The completion is called either way.
    func run(_ completion: @escaping () -> Void = {}) {
        guard info.requiresUnlock, DeviceLockResolver.resolve() else {
            perform()
            return completion()
        }
        UnlockDeviceUseCase()() { unlocked in
            if unlocked { self.perform() } else { self.onChange() }
            completion()
        }
    }

    private func perform() {
        action.perform()
        NotificationCenter.default.post(name: Notification.Name(ASPActionDidChangeNotification), object: info.identifier)
    }
}

//
//  ActionInstanceResolver.swift
//  ActionSupport
//

import ActionSupportAPI
import Foundation

/// Loads a provider's code and creates its action. Only SpringBoard uses this.
enum ActionInstanceResolver {
    private static var instances: [String: ASPAction] = [:]

    static func resolve(_ action: ActionDescription) -> ASPAction? {
        let key = "\(action.providerIdentifier)/\(action.identifier)"
        if let instance = instances[key] { return instance }
        do {
            try action.bundle.loadAndReturnError()
        } catch {
            NSLog("[ActionSupport] Couldn't load %@: %@", action.bundle.bundlePath, "\(error)")
            return nil
        }
        guard let type = action.bundle.classNamed(action.className) as? NSObject.Type,
              let instance = type.init() as? ASPAction
        else {
            NSLog("[ActionSupport] %@ has no ASPAction class named %@", action.bundle.bundlePath, action.className)
            return nil
        }
        instances[key] = instance
        return instance
    }
}

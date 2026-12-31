import ActionSupportAPI

/// The name in `@objc` must match `ASPClass` in Info.plist.
/// Docs: https://github.com/ginsudev/ActionSupport/tree/main/docs
@objc(@@PROJECTNAME@@Action)
final class @@PROJECTNAME@@Action: NSObject, ASPAction {
    func perform() {
        // Runs when the user presses the button.
    }
}

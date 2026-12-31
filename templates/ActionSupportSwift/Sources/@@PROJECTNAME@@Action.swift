import ActionSupportAPI
import AudioToolbox

/// Vibrates. The name in `@objc` must match `ASPClass` in Info.plist.
@objc(@@PROJECTNAME@@Action)
final class @@PROJECTNAME@@Action: NSObject, ASPAction {
    func perform() {
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }
}

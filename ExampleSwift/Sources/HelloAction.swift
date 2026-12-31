import ActionSupportAPI
import UIKit

/// Shows a greeting for two seconds.
@objc(ASPExampleSwiftHelloAction)
final class HelloAction: NSObject, ASPAction {
    func perform() {
        NSLog("[ActionSupportExampleSwift] hello")
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        // Its own window, so it's above both the lock screen and Control Centre.
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert
        window.isUserInteractionEnabled = false
        let label = UILabel()
        label.text = "Hello from a tweak"
        label.font = .preferredFont(forTextStyle: .title2)
        label.textColor = .black
        label.backgroundColor = .systemYellow
        label.textAlignment = .center
        label.frame = CGRect(x: 40, y: window.bounds.midY, width: window.bounds.width - 80, height: 60)
        window.addSubview(label)
        window.isHidden = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { window.isHidden = true }
    }
}

/// A toggle that only remembers its state.
@objc(ASPExampleSwiftStarAction)
final class StarAction: NSObject, ASPAction {
    private(set) var isOn = false

    func perform() {
        isOn.toggle()
        NSLog("[ActionSupportExampleSwift] star is %@", isOn ? "on" : "off")
    }
}

/// Shows something private, so its Info.plist entry has `ASPRequiresUnlock`. It only runs once the device is unlocked.
@objc(ASPExampleSwiftPrivateAction)
final class PrivateAction: NSObject, ASPAction {
    private var window: UIWindow?

    /// Used on the lock screen and in Control Centre instead of the bundle's image, which the pickers still need.
    var image: UIImage? { UIImage(systemName: "lock.doc.fill") }

    func perform() {
        NSLog("[ActionSupportExampleSwift] private note")
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        let alert = UIAlertController(title: "Private Note", message: "Only you can see this.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in self.window = nil })
        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert
        window.rootViewController = UIViewController()
        window.isHidden = false
        window.rootViewController?.present(alert, animated: true)
        self.window = window
    }
}

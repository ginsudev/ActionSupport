import ActionSupportAPI
import UIKit

/// Shows a greeting on the lock screen for two seconds.
@objc(ASPExampleHelloAction)
final class HelloAction: NSObject, ASPAction {
    func perform() {
        NSLog("[ActionSupportExample] hello")
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).flatMap(\.windows)
            .last(where: { !$0.isHidden && NSStringFromClass(type(of: $0)) == "SBCoverSheetWindow" })
        else { return }
        let label = UILabel()
        label.text = "Hello from a tweak"
        label.font = .preferredFont(forTextStyle: .title2)
        label.textColor = .black
        label.backgroundColor = .systemYellow
        label.textAlignment = .center
        label.frame = CGRect(x: 40, y: window.bounds.midY, width: window.bounds.width - 80, height: 60)
        window.addSubview(label)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { label.removeFromSuperview() }
    }
}

/// A toggle that only remembers its state.
@objc(ASPExampleStarAction)
final class StarAction: NSObject, ASPAction {
    private(set) var isOn = false

    func perform() {
        isOn.toggle()
        NSLog("[ActionSupportExample] star is %@", isOn ? "on" : "off")
    }
}

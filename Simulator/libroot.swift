// Stands in for libroot. Paths on the device are read from a folder on the Mac.
import Foundation
public func jbRootPath(_ path: String) -> String { (ProcessInfo.processInfo.environment["AS_ROOT"] ?? "") + path }

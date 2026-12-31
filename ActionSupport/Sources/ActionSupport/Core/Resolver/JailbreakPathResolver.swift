//
//  JailbreakPathResolver.swift
//  ActionSupport
//

import Foundation
import libroot

/// Finds where a jailbreak file really is on rootful, rootless and RootHide.
enum JailbreakPathResolver {
    /// RootHide's randomly named folder, taken from where this dylib was loaded. Nil on other jailbreaks.
    private static let rootHideFolder: String? = {
        var info = Dl_info()
        guard dladdr(#dsohandle, &info) != 0, let name = info.dli_fname else { return nil }
        let parts = URL(fileURLWithPath: String(cString: name)).resolvingSymlinksInPath().pathComponents
        guard let index = parts.firstIndex(where: { $0.hasPrefix(".jbroot-") }) else { return nil }
        return NSString.path(withComponents: Array(parts[...index]))
    }()

    static func resolve(_ path: String) -> String {
        rootHideFolder.map { $0 + path } ?? jbRootPath(path)
    }
}

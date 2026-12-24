// SPDX-License-Identifier: GPL-2.0-or-later

import Foundation

public enum LiveContainer {
    /// A UI and file-import hint only. Never retain the path or infer JIT permission.
    public static var isGuest: Bool {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        return getenv("LC_HOME_PATH") != nil
        #else
        return false
        #endif
    }

    public static let appSettingsGuide = URL(string: "https://livecontainer.github.io/docs/guides/app-settings")
}

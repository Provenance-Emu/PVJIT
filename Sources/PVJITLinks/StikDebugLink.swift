// Copyright 2024 DolphiniOS Project
// SPDX-License-Identifier: GPL-2.0-or-later

import Foundation
import Foundation

/// Builds links for the current app. The host controls availability and presentation.
public enum StikDebugLink {
    private static let scheme = "stikdebug"
    private static let brokerScript = "universal.js"

    /// Formats the current process request without launching another application.
    public static func makeEnableJITURL(bundleID: String) -> URL? {
        let allowed = CharacterSet(charactersIn:
            "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.")
        let safeBundleID = bundleID.addingPercentEncoding(withAllowedCharacters: allowed) ?? bundleID
        return URL(string:
            "\(scheme)://enable-jit?bundle-id=\(safeBundleID)&pid=\(getpid())"
                + "&script-name=\(brokerScript)")
    }
}

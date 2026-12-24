// Copyright 2026 DolphiniOS Project
// SPDX-License-Identifier: GPL-2.0-or-later

import Foundation
import XCTest
import PVJITLinks

final class StikDebugLinkTests: XCTestCase {
    func testRequestTargetsCurrentProcessUsingStikDebugScript() throws {
        let bundleID = "org.example.iCube+guest&pid=42"
        let url = try XCTUnwrap(StikDebugLink.makeEnableJITURL(bundleID: bundleID))
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        XCTAssertEqual(components.scheme, "stikdebug")
        XCTAssertEqual(components.host, "enable-jit")
        XCTAssertEqual(components.queryItems, [
            URLQueryItem(name: "bundle-id", value: bundleID),
            URLQueryItem(name: "pid", value: String(getpid())),
            URLQueryItem(name: "script-name", value: "universal.js"),
        ])
    }
}

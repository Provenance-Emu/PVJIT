// SPDX-License-Identifier: GPL-2.0-or-later

import XCTest
@testable import PVLiveContainer

final class LiveContainerTests: XCTestCase {
    func testSelectionIsConsumedOnceInPickerOrder() {
        var pending = PendingImport()
        let files = ["B.rvz", "A.iso"].map { URL(fileURLWithPath: $0) }
        pending.urls = files
        XCTAssertEqual(pending.take(), files)
        XCTAssertNil(pending.take())
    }

    func testCancellationDoesNotDeliverAnImport() {
        var pending = PendingImport()
        XCTAssertNil(pending.take())
        pending.urls = [URL(fileURLWithPath: "Game.rvz")]
        pending.urls = []
        XCTAssertNil(pending.take())
    }

    func testHostHintIsRestrictedToIOSGuests() {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        XCTAssertEqual(LiveContainer.isGuest, getenv("LC_HOME_PATH") != nil)
        #else
        XCTAssertFalse(LiveContainer.isGuest)
        #endif
    }
}

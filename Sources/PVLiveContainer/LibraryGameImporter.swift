// SPDX-License-Identifier: GPL-2.0-or-later

import Foundation

/// A dismissal can follow either a selection or cancellation. Consume once
/// so a later interactive dismissal cannot re-import an earlier selection.
struct PendingImport {
    var urls: [URL] = []

    mutating func take() -> [URL]? {
        defer { urls = [] }
        return urls.isEmpty ? nil : urls
    }
}

#if os(iOS) || os(macOS) || os(visionOS)
import SwiftUI
import UniformTypeIdentifiers

public extension View {
    /// Guests can stall before an open-in-place picker returns. Request copies
    /// up front, while leaving the standard SwiftUI importer intact elsewhere.
    @ViewBuilder
    func libraryGameImporter(
        isPresented: Binding<Bool>,
        types: [UTType],
        completion: @escaping (Result<[URL], Error>) -> Void
    ) -> some View {
        #if os(iOS)
        if LiveContainer.isGuest {
            modifier(GuestImporter(isPresented: isPresented, types: types, completion: completion))
        } else {
            fileImporter(isPresented: isPresented, allowedContentTypes: types, allowsMultipleSelection: true, onCompletion: completion)
        }
        #else
        fileImporter(isPresented: isPresented, allowedContentTypes: types, allowsMultipleSelection: true, onCompletion: completion)
        #endif
    }
}

#if os(iOS)
private struct GuestImporter: ViewModifier {
    @Binding var isPresented: Bool
    let types: [UTType]
    let completion: (Result<[URL], Error>) -> Void
    @State private var selection = PendingImport()

    func body(content: Content) -> some View {
        // A host may present an import queue immediately in its completion.
        content.sheet(isPresented: $isPresented, onDismiss: {
            if let urls = selection.take() { completion(.success(urls)) }
        }) {
            LibraryDocumentPicker(types: types, allowsMultipleSelection: true, asCopy: true) { urls in
                selection.urls = urls
                isPresented = false
            }
        }
    }
}
#endif
#endif

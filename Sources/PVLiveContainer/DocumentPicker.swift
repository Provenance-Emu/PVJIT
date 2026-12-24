// SPDX-License-Identifier: GPL-2.0-or-later

#if os(iOS)
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// Use in an app-owned sheet when the native path also uses a UIKit picker.
public struct LibraryDocumentPicker: UIViewControllerRepresentable {
    private let types: [UTType]
    private let multiple: Bool
    private let asCopy: Bool
    private let finish: ([URL]) -> Void

    /// Cancellation delivers an empty selection. Callers own sheet dismissal.
    public init(types: [UTType], allowsMultipleSelection: Bool, asCopy: Bool,
                finish: @escaping ([URL]) -> Void) {
        self.types = types
        self.multiple = allowsMultipleSelection
        self.asCopy = asCopy
        self.finish = finish
    }

    public func makeCoordinator() -> Coordinator { Coordinator(finish: finish) }

    public func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: asCopy)
        picker.allowsMultipleSelection = multiple
        picker.delegate = context.coordinator
        picker.modalPresentationStyle = .pageSheet
        return picker
    }

    public func updateUIViewController(_ controller: UIDocumentPickerViewController, context: Context) {
        context.coordinator.finish = finish
        controller.allowsMultipleSelection = multiple
    }

    public final class Coordinator: NSObject, UIDocumentPickerDelegate {
        fileprivate var finish: ([URL]) -> Void

        fileprivate init(finish: @escaping ([URL]) -> Void) { self.finish = finish }

        public func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            finish(urls)
        }

        public func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            finish([])
        }
    }
}
#endif

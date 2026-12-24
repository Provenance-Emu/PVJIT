# PVJIT

Extracted from [Provenance](https://github.com/Provenance-Emu/Provenance/tree/b92a07f14c2400a3a6f386b3ff3816430e862354/PVJIT). The source package exports JITManager, PVJIT, PVJIT-Static and PVJIT-Dynamic. Use the JITManager product when the host owns its UI.

Run `xcrun swift test` on macOS with Xcode selected. This suite does not validate device-specific behavior. App distribution policies, entitlements and emulator initialization remain host responsibilities.

See LICENSE.md and the per-file notices. Dolphin-derived files retain their GPL-2.0-or-later notices. The GPL text is in license.txt.

Use the PVJITLinks product for URL formatting alone. It has no dependency on JITManager or SideKit. The host remains responsible for UI, availability and its emulator backend.

Use the source-only PVLiveContainer product for LiveContainer.isGuest and
LiveContainer.appSettingsGuide. It has no JIT manager or SideKit dependency.
On iOS, libraryGameImporter requests copies in guests and delivers a nonempty
selection after the picker dismisses. Keep native Copy/Move choices off for
these temporary copies. Apps with custom sheets can embed LibraryDocumentPicker
and explicitly choose copy mode, selection count and cancellation behavior.

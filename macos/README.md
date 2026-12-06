# macOS build stubs

## AGL.framework (stub)

macOS SDK 14 and later no longer ship the long-deprecated `AGL` framework, but
Qt 6.7's module metadata (`qt_lib_gui_private.pri` and `QtGui.prl`) still list
`-framework AGL` as a GUI dependency. QUVCView does not use AGL, yet the linker
fails with `ld: framework 'AGL' not found` before it can produce the app.

`AGL.framework/AGL.tbd` is an empty text-based (`.tbd`) linker stub that exports
no symbols. `QUVCView.pro` adds this directory to the framework search path on
macOS (`QMAKE_LFLAGS += -F$$PWD/macos`) so the unused `-framework AGL` reference
resolves. Nothing from AGL is actually linked or used at runtime.

Remove this once Qt ships module files that no longer reference AGL.

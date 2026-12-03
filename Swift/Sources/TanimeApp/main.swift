import AppKit

// Entry point senza storyboard: l'app nasce tutta da codice (macOS 10.15+).
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()

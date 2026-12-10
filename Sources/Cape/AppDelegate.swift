import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let modules = AppModules()
    private var controller: NotchController!

    func applicationDidFinishLaunching(_ notification: Notification) {
        AppIconChoice.applyAtLaunch()        // the icon picked in Settings › General
        setupMainMenu()
        if Screenshots.outputDir != nil { Screenshots.capture(modules); return }
        controller = NotchController(modules: modules)
        modules.voice.preloadIfReady()   // warm the dictation model so the first use isn't slow
    }

    /// A minimal main menu. It shows only while Settings is open (Cape is a
    /// regular app then); the standard Edit items make ⌘A / ⌘C / ⌘V / ⌘X / ⌘Z
    /// work in text fields, and ⌘W closes the window.
    private func setupMainMenu() {
        let mainMenu = NSMenu()

        let appItem = NSMenuItem()
        mainMenu.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Quit Cape",
                        action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appItem.submenu = appMenu

        let fileItem = NSMenuItem()
        mainMenu.addItem(fileItem)
        let fileMenu = NSMenu(title: "File")
        fileMenu.addItem(withTitle: "Close Window",
                         action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        fileItem.submenu = fileMenu

        let editItem = NSMenuItem()
        mainMenu.addItem(editItem)
        let editMenu = NSMenu(title: "Edit")
        editMenu.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        editMenu.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        editMenu.addItem(.separator())
        editMenu.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        editMenu.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        editMenu.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        editMenu.addItem(withTitle: "Select All",
                         action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        editItem.submenu = editMenu

        NSApp.mainMenu = mainMenu
    }
}

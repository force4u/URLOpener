import SwiftUI

@main
struct URLAppOpenerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(width: 560, height: 360)
        }
        .windowResizability(.contentSize)
        .windowStyle(.titleBar)
        .windowToolbarStyle(.unified(showsTitle: false))

        .commands {
            CommandGroup(replacing: .newItem) { }

            CommandMenu("ファイル") {
                Text("WEBLOCファイルは画面へドラッグ&ドロップしてください")
                Divider()
                Button("終了") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q")
            }
        }
    }
}

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct OpenableApp: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let url: URL
}

private func firstLineOf(_ text: String) -> String {
    text.components(separatedBy: .newlines).first ?? ""
}

struct ContentView: View {
    @State private var urlText: String = ""
    @State private var openableApps: [OpenableApp] = []
    @State private var selectedAppURLs: Set<URL> = []
    @State private var showingImporter = false
    @State private var statusMessage: String = ""

    var body: some View {
        VStack(spacing: 0) {
            mainArea

            footerArea
        }
        .toolbar {
            // ボタンを右側へ寄せるためのスペース
            ToolbarItem(placement: .automatic) {
                Spacer()
            }

            ToolbarItemGroup(placement: .automatic) {
                Button {
                    showHelp()
                } label: {
                    Label("ヘルプ", systemImage: "questionmark.circle")
                }
                .help("使い方を表示")

                Button {
                    NSApplication.shared.keyWindow?.performClose(nil)
                } label: {
                    Label("閉じる", systemImage: "xmark")
                }
                .help("ウインドウを閉じる")
            }
        }
        .onAppear {
            loadApps()
            loadClipboardTextIfAvailable()
        }
        .onChange(of: urlText) { _, newValue in
            // URL用途なので、改行がある場合は1行目だけを使用
            let firstLine = firstLineOf(newValue)

            if newValue != firstLine {
                urlText = firstLine
            }
        }
        .fileImporter(
            isPresented: $showingImporter,
            allowedContentTypes: [
                UTType(filenameExtension: "webloc")!
            ],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let fileURL = urls.first else {
                    return
                }

                openWebloc(fileURL)

            case .failure(let error):
                statusMessage = "読み込み失敗: \(error.localizedDescription)"
            }
        }
    }
    private var toolbarArea: some View {
        HStack {
            Text("URL App Opener")
                .font(.headline)

            Spacer()

            Button("Help") {
                showHelp()
            }

            Button("×") {
                NSApplication.shared.keyWindow?.close()
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    private var mainArea: some View {
        HStack(alignment: .top, spacing: 12) {
            leftPane
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            rightPane
                .frame(width: 136)
        }
        .padding(12)
        .overlay {
            Color.clear
                .onDrop(
                    of: [
                        UTType.fileURL,
                        UTType.url,
                        UTType.utf8PlainText,
                        UTType.plainText,
                        UTType.text
                    ],
                    isTargeted: nil
                ) { providers in
                    handleDrop(providers: providers)
                }
        }
    }

    private var leftPane: some View {
        VStack(spacing: 10) {
            TextField(
                "URLを入力、またはドロップ",
                text: Binding(
                    get: {
                        firstLineOf(urlText)
                    },
                    set: { newValue in
                        urlText = firstLineOf(newValue)
                    }
                )
            )
            .textFieldStyle(.roundedBorder)
            .font(.system(size: 13, design: .monospaced))
            .controlSize(.large)
            .lineLimit(1)
            .onDrop(
                of: [.fileURL, .text],
                isTargeted: nil
            ) { providers in
                handleDrop(providers: providers)
            }

            List(
                openableApps,
                id: \.url,
                selection: $selectedAppURLs
            ) { app in
                Text(app.name)
                    .tag(app.url)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var rightPane: some View {
        VStack(spacing: 8) {
            actionButton(
                "セット",
                systemImage: "clipboard"
            ) {
                setFromClipboard()
            }

            actionButton(
                "開く",
                systemImage: "arrow.up.forward.app"
            ) {
                openURLInSelectedApps()
            }

            actionButton(
                "コピー",
                systemImage: "doc.on.doc"
            ) {
                copyURL()
            }

            actionButton(
                "保存",
                systemImage: "square.and.arrow.down"
            ) {
                saveAsWebloc()
            }

            actionButton(
                "終了",
                systemImage: "power"
            ) {
                NSApplication.shared.terminate(nil)
            }

            Spacer(minLength: 0)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }

    private func actionButton(
        _ title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 15))
                    .frame(width: 20)

                Text(title)
                    .font(.system(size: 14, weight: .medium))

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 6)
            .frame(maxWidth: .infinity, minHeight: 26)
            .contentShape(Rectangle())
        }
    }

    private var footerArea: some View {
        VStack(spacing: 0) {
            Divider()
            HStack {
                Text(statusMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 4)
            .padding(.bottom, 5)
            .frame(height: 24)
        }
    }

    private func loadApps() {
        let testURL = URL(string: "http://example.com")!

        guard let appURLs = LSCopyApplicationURLsForURL(testURL as CFURL, .all)?.takeRetainedValue() as? [URL] else {
            openableApps = []
            return
        }

        let apps = appURLs.map { appURL in
            OpenableApp(
                name: FileManager.default.displayName(atPath: appURL.path),
                url: appURL
            )
        }
            .sorted { first, second in
                first.name.localizedCaseInsensitiveCompare(second.name) == .orderedAscending
            }

        openableApps = apps

        if let defaultAppURL = NSWorkspace.shared.urlForApplication(toOpen: testURL) {
            selectedAppURLs = [defaultAppURL]
        }
    }

    private func loadClipboardTextIfAvailable() {
        let pasteboard = NSPasteboard.general
        if let text = pasteboard.string(forType: .string), !text.isEmpty {
            urlText = text
        }
    }

    private func setFromClipboard() {
        let pasteboard = NSPasteboard.general
        if let text = pasteboard.string(forType: .string) {
            urlText = text
            statusMessage = "クリップボードの内容をセットしました。"
        } else {
            statusMessage = "クリップボードに文字列がありません。"
        }
    }

    private func copyURL() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(urlText, forType: .string)
        statusMessage = "URLをコピーしました。"
    }

    private func openURLInSelectedApps() {
        let trimmed = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            statusMessage = "URLが空です。"
            return
        }

        let normalized = WeblocDocument.normalizedURLString(trimmed)

        guard let targetURL = URL(string: normalized) else {
            statusMessage = "URLとして解釈できません。"
            return
        }

        if selectedAppURLs.isEmpty {
            NSWorkspace.shared.open(targetURL)
            statusMessage = "既定アプリで開きました。"
            return
        }

        for appURL in selectedAppURLs {
            let configuration = NSWorkspace.OpenConfiguration()
            NSWorkspace.shared.open([targetURL], withApplicationAt: appURL, configuration: configuration)
        }

        statusMessage = "\(selectedAppURLs.count)個のアプリで開きました。"
    }

    private func saveAsWebloc() {
        let trimmed = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            statusMessage = "保存するURLがありません。"
            return
        }

        guard let desktopURL = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else {
            statusMessage = "デスクトップの取得に失敗しました。"
            return
        }

        let baseName = WeblocDocument.suggestedFilename(for: trimmed)
        let saveURL = uniqueFileURL(in: desktopURL, preferredName: baseName)

        do {
            try WeblocDocument.writeURL(trimmed, to: saveURL)
            statusMessage = "保存しました: \(saveURL.lastPathComponent)"
        } catch {
            statusMessage = "保存失敗: \(error.localizedDescription)"
        }
    }

    private func uniqueFileURL(in directory: URL, preferredName: String) -> URL {
        let ext = (preferredName as NSString).pathExtension
        let base = (preferredName as NSString).deletingPathExtension

        var candidate = directory.appendingPathComponent(preferredName)
        var index = 2

        while FileManager.default.fileExists(atPath: candidate.path) {
            let filename = "\(base) \(index).\(ext)"
            candidate = directory.appendingPathComponent(filename)
            index += 1
        }

        return candidate
    }

    private func openWebloc(_ fileURL: URL) {
        do {
            let text = try WeblocDocument.readURL(from: fileURL)
            urlText = text
            statusMessage = "WEBLOCを読み込みました。"
        } catch {
            statusMessage = "WEBLOC読み込み失敗: \(error.localizedDescription)"
        }
    }

    private func handleDrop(providers: [NSItemProvider]) -> Bool {
        // 1. ファイルとして渡されたものを優先
        if let provider = providers.first(where: {
            $0.hasItemConformingToTypeIdentifier(
                UTType.fileURL.identifier
            )
        }) {
            return loadDroppedURL(from: provider)
        }

        // 2. 選択テキスト
        if let provider = providers.first(where: {
            $0.canLoadObject(ofClass: String.self)
        }) {
            _ = provider.loadObject(ofClass: String.self) { text, error in
                DispatchQueue.main.async {
                    guard let text else {
                        statusMessage = """
                        テキストの取得に失敗しました: \
                        \(error?.localizedDescription ?? "内容を取得できませんでした")
                        """
                        return
                    }

                    setDroppedText(text)
                }
            }

            return true
        }

        // 3. リンク先URLとして渡されたWEBLOCやブラウザのリンク
        if let provider = providers.first(where: {
            $0.canLoadObject(ofClass: URL.self)
        }) {
            return loadDroppedURL(from: provider)
        }

        statusMessage = "WEBLOCファイルまたはテキストをドロップしてください。"
        return false
    }

    private func loadDroppedURL(from provider: NSItemProvider) -> Bool {
        guard provider.canLoadObject(ofClass: URL.self) else {
            statusMessage = "ドロップしたファイルのURLを取得できませんでした。"
            return false
        }

        _ = provider.loadObject(ofClass: URL.self) { droppedURL, error in
            DispatchQueue.main.async {
                guard let droppedURL else {
                    statusMessage = """
                    URLの取得に失敗しました: \
                    \(error?.localizedDescription ?? "内容を取得できませんでした")
                    """
                    return
                }

                if droppedURL.isFileURL {
                    // ファイルとして受け付けるのはWEBLOCだけ
                    guard droppedURL.pathExtension.lowercased() == "webloc" else {
                        statusMessage = "ファイルのドロップはWEBLOCのみ対応しています。"
                        return
                    }

                    openWebloc(droppedURL)
                } else {
                    // WEBLOCがリンク先URLとして渡された場合も表示する
                    setDroppedText(droppedURL.absoluteString)
                }
            }
        }

        return true
    }

    private func setDroppedText(_ text: String) {
        // 入力済みの内容への追記ではなく、全体を置き換える
        urlText = firstLineOf(text)
        statusMessage = "ドロップした内容をセットしました。"
    }

    private func showHelp() {
        let alert = NSAlert()
        alert.messageText = "使い方"
        alert.informativeText = """
        URLまたはテキストを入力し、アプリを選んで開けます。
        WEBLOCファイルのドラッグ&ドロップにも対応しています。
        """
        alert.runModal()
    }
}

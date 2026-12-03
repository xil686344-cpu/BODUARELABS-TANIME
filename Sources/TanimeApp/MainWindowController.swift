import AppKit
import TanimeCore

/// Finestra principale Tanime: apri video, lingue, genera, anteprima, export.
final class MainWindowController: NSWindowController {

    private let controller: TanimeController
    private let languages = Language.initial

    private var fileLabel: NSTextField!
    private var sourcePopup: NSPopUpButton!
    private var targetPopup: NSPopUpButton!
    private var modelPopup: NSPopUpButton!
    private var generateBtn: NSButton!
    private var progressBar: NSProgressIndicator!
    private var statusLabel: NSTextField!
    private var engineLabel: NSTextField!
    private var previewView: NSTextView!

    init(controller: TanimeController) {
        self.controller = controller
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 940, height: 720),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        win.title = "Tanime — Auto Sub"
        win.center()
        super.init(window: win)
        buildUI()
        controller.onUpdate = { [weak self] in self?.refresh() }
        controller.onPreview = { [weak self] srt in
            self?.previewView.string = srt
        }
        refreshEngines()
        refresh()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) non supportato")
    }

    // MARK: - UI

    private func buildUI() {
        guard let content = window?.contentView else { return }
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16)
        ])

        let title = NSTextField(labelWithString: "Tanime — Auto Sub")
        title.font = NSFont.boldSystemFont(ofSize: 26)
        let sub = NSTextField(labelWithString: "Video → lingua rilevata → sottotitoli nella lingua di destinazione, con i timestamp originali.")
        sub.textColor = .secondaryLabelColor
        stack.addArrangedSubview(title)
        stack.addArrangedSubview(sub)
        stack.addArrangedSubview(fileRow())
        stack.addArrangedSubview(optionsRow())
        stack.addArrangedSubview(actionRow())
        stack.addArrangedSubview(previewScroll())
        stack.addArrangedSubview(exportRow())
        stack.addArrangedSubview(footer())
    }

    private func fileRow() -> NSView {
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 8
        row.alignment = .centerY
        let openBtn = NSButton(title: "Apri video…", target: self, action: #selector(openVideo))
        openBtn.bezelStyle = .rounded
        fileLabel = NSTextField(labelWithString: "nessun video")
        fileLabel.textColor = .secondaryLabelColor
        fileLabel.lineBreakMode = .byTruncatingMiddle
        row.addArrangedSubview(openBtn)
        row.addArrangedSubview(fileLabel)
        return row
    }

    private func optionsRow() -> NSView {
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 8
        row.alignment = .centerY

        sourcePopup = NSPopUpButton()
        sourcePopup.addItems(withTitles: languages.map { $0.name })
        sourcePopup.selectItem(at: 0)
        sourcePopup.target = self
        sourcePopup.action = #selector(sourceChanged(_:))

        targetPopup = NSPopUpButton()
        targetPopup.addItems(withTitles: languages.filter { $0.code != "auto" }.map { $0.name })
        if let idx = languages.filter({ $0.code != "auto" }).firstIndex(where: { $0.code == "it" }) {
            targetPopup.selectItem(at: idx)
        }
        targetPopup.target = self
        targetPopup.action = #selector(targetChanged(_:))

        modelPopup = NSPopUpButton()
        modelPopup.addItems(withTitles: ["tiny · veloce", "base · equilibrato", "small · anime"])
        modelPopup.selectItem(at: 1)
        modelPopup.target = self
        modelPopup.action = #selector(modelChanged(_:))

        row.addArrangedSubview(NSTextField(labelWithString: "Lingua video:"))
        row.addArrangedSubview(sourcePopup)
        row.addArrangedSubview(NSTextField(labelWithString: "Sottotitoli:"))
        row.addArrangedSubview(targetPopup)
        row.addArrangedSubview(NSTextField(labelWithString: "Modello:"))
        row.addArrangedSubview(modelPopup)
        return row
    }

    private func actionRow() -> NSView {
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 8
        row.alignment = .centerY
        generateBtn = NSButton(title: "Genera sottotitoli", target: self, action: #selector(generate))
        generateBtn.bezelStyle = .rounded
        generateBtn.keyEquivalent = "\r"
        generateBtn.keyEquivalentModifierMask = .command
        progressBar = NSProgressIndicator()
        progressBar.style = .bar
        progressBar.minValue = 0
        progressBar.maxValue = 1
        progressBar.doubleValue = 0
        progressBar.controlSize = .regular
        row.addArrangedSubview(generateBtn)
        row.addArrangedSubview(progressBar)
        return row
    }

    private func previewScroll() -> NSScrollView {
        previewView = NSTextView()
        previewView.isEditable = false
        previewView.isRichText = false
        previewView.font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        previewView.string = "L'anteprima SRT apparirà qui."
        let scroll = NSScrollView()
        scroll.documentView = previewView
        scroll.hasVerticalScroller = true
        scroll.borderType = .bezelBorder
        scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 220).isActive = true
        return scroll
    }

    private func exportRow() -> NSView {
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 8
        let srtOrig = NSButton(title: "Esporta .srt originale", target: self, action: #selector(exportOrig))
        srtOrig.bezelStyle = .rounded
        let srtTr = NSButton(title: "Esporta .srt tradotti", target: self, action: #selector(exportTrans))
        srtTr.bezelStyle = .rounded
        let mp4 = NSButton(title: "Esporta MP4 con sottotitoli", target: self, action: #selector(exportMp4))
        mp4.bezelStyle = .rounded
        row.addArrangedSubview(srtOrig)
        row.addArrangedSubview(srtTr)
        row.addArrangedSubview(mp4)
        return row
    }

    private func footer() -> NSView {
        statusLabel = NSTextField(labelWithString: "")
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.font = NSFont.systemFont(ofSize: 12)
        engineLabel = NSTextField(labelWithString: "")
        engineLabel.textColor = .secondaryLabelColor
        engineLabel.font = NSFont.systemFont(ofSize: 11)
        let col = NSStackView()
        col.orientation = .vertical
        col.spacing = 4
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 6
        row.addArrangedSubview(NSTextField(labelWithString: "🔒"))
        row.addArrangedSubview(statusLabel)
        col.addArrangedSubview(row)
        col.addArrangedSubview(engineLabel)
        return col
    }

    // MARK: - Refresh

    private func refresh() {
        fileLabel.stringValue = "\(controller.videoName)  \(controller.videoInfo)"
        statusLabel.stringValue = controller.status
        progressBar.doubleValue = controller.progress
        generateBtn.isEnabled = !controller.running && controller.videoURL != nil
        refreshEngines()
    }

    private func refreshEngines() {
        let urls = WhisperTranscriber.standardURLs()
        let variant = ["tiny", "base", "small"][modelPopup.indexOfSelectedItem]
        let wst = WhisperTranscriber.status(cliURL: urls.cli, modelsDir: urls.models, variant: variant)
        let ast = ArgosTranslator.status()
        engineLabel.stringValue = "whisper: \(wst.ready ? "✓" : "✗")  ·  argos: \(ast.ready ? "✓" : "✗")"
    }

    // MARK: - Actions

    @objc private func openVideo() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["mp4", "m4v", "mov", "mkv", "avi"]
        panel.allowsMultipleSelection = false
        panel.beginSheetModal(for: window!) { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            self?.controller.openVideo(url)
        }
    }

    @objc private func sourceChanged(_ sender: NSPopUpButton) {
        controller.sourceLanguage = languages[sender.indexOfSelectedItem]
    }

    @objc private func targetChanged(_ sender: NSPopUpButton) {
        controller.targetLanguage = languages.filter { $0.code != "auto" }[sender.indexOfSelectedItem]
    }

    @objc private func modelChanged(_ sender: NSPopUpButton) {
        controller.modelVariant = ["tiny", "base", "small"][sender.indexOfSelectedItem]
        refreshEngines()
    }

    @objc private func generate() {
        previewView.string = ""
        controller.generate()
    }

    @objc private func exportOrig() {
        controller.exportSRT(track: controller.originalTrack, suffix: "orig")
    }

    @objc private func exportTrans() {
        controller.exportSRT(track: controller.translatedTrack, suffix: controller.translatedTrack?.languageCode ?? "sub")
    }

    @objc private func exportMp4() {
        controller.exportMP4()
    }
}

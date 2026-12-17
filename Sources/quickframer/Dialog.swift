import AppKit

/// The fields chosen last time, shared by the dialog and the command line.
enum Settings {
    private static let store = UserDefaults(suiteName: "dev.studiojin.quickframer") ?? .standard

    static var fields: [Field] {
        get {
            guard let names = store.stringArray(forKey: "fields") else { return Field.defaults }
            return names.compactMap(Field.init(rawValue:))
        }
        set { store.set(newValue.map(\.rawValue), forKey: "fields") }
    }

    static var size: Frame.Size {
        get { store.string(forKey: "size").flatMap(Frame.Size.init(rawValue:)) ?? .original }
        set { store.set(newValue.rawValue, forKey: "size") }
    }

    static var outline: Bool {
        get { store.bool(forKey: "outline") }
        set { store.set(newValue, forKey: "outline") }
    }

    static var style: Frame.Style {
        get { Frame.Style(fields: fields, size: size, outline: outline) }
        set { fields = newValue.fields; size = newValue.size; outline = newValue.outline }
    }
}

/// Native prompt used by the Finder Quick Action, which can only pass file paths.
enum Dialog {
    private static var ko: Bool { Localized.isKorean }

    static func prepareApp() {
        let app = NSApplication.shared
        app.setActivationPolicy(.accessory)
        app.activate(ignoringOtherApps: true)
    }

    /// Asks what to print and how big. Returns nil on cancel; saves the choice otherwise.
    static func ask(photoCount: Int, sample: Exif?) -> Frame.Style? {
        prepareApp()
        let saved = Settings.style
        let chosen = saved.fields
        // Fixed frames: NSAlert clips accessory views it can't measure up front.
        let width: CGFloat = 320, rowH: CGFloat = 22, previewH: CGFloat = 40, optionsH: CGFloat = 16 + 26 + rowH
        let height = CGFloat(Field.allCases.count) * rowH + (sample == nil ? 0 : previewH + 8) + optionsH
        let container = NSView(frame: NSRect(x: 0, y: 0, width: width, height: height))

        // Bottom: size menu and outline checkbox, under a separator.
        let outline = NSButton(checkboxWithTitle: ko ? "가장 바깥에 1px 회색 테두리" : "1px grey outline around the edge", target: nil, action: nil)
        outline.state = saved.outline ? .on : .off
        outline.frame = NSRect(x: 0, y: 0, width: width, height: rowH)
        let sizeLabel = NSTextField(labelWithString: ko ? "크기 (긴 변)" : "Size (long edge)")
        sizeLabel.frame = NSRect(x: 0, y: rowH + 4, width: 110, height: 20)
        let sizes = NSPopUpButton(frame: NSRect(x: 110, y: rowH + 1, width: width - 110, height: 25), pullsDown: false)
        sizes.addItems(withTitles: Frame.Size.allCases.map(\.label))
        sizes.selectItem(at: Frame.Size.allCases.firstIndex(of: saved.size) ?? 0)
        let line = NSBox(frame: NSRect(x: 0, y: rowH + 26 + 7, width: width, height: 1))
        line.boxType = .separator
        [outline, sizeLabel, sizes, line].forEach(container.addSubview)

        let preview = NSTextField(wrappingLabelWithString: "")
        preview.font = .systemFont(ofSize: 11)
        preview.textColor = .secondaryLabelColor
        preview.frame = NSRect(x: 0, y: optionsH, width: width, height: previewH)

        var boxes: [(Field, NSButton)] = []
        let handler = PreviewUpdater()
        handler.update = { [preview] in
            guard let sample else { return }
            let picked = boxes.filter { $0.1.state == .on }.map(\.0)
            let (t, d) = sample.lines(picked)
            let text = [t, d].filter { !$0.isEmpty }.joined(separator: "\n")
            preview.stringValue = text.isEmpty ? (ko ? "(글씨 없이 프레임만)" : "(frame only, no text)") : text
        }
        var y = height
        for f in Field.allCases {
            y -= rowH
            let box = NSButton(checkboxWithTitle: f.label, target: handler, action: #selector(PreviewUpdater.changed))
            box.state = chosen.contains(f) ? .on : .off
            if let v = sample?.values[f] { box.title = "\(f.label)  —  \(v)" }
            box.frame = NSRect(x: 0, y: y, width: width, height: rowH)
            container.addSubview(box)
            boxes.append((f, box))
        }
        if sample != nil { container.addSubview(preview) }
        handler.changed()

        let alert = NSAlert()
        alert.messageText = ko ? "EXIF 프레임" : "EXIF frame"
        if let icon = NSImage(systemSymbolName: "camera.viewfinder", accessibilityDescription: nil)?
            .withSymbolConfiguration(.init(pointSize: 40, weight: .regular)) { alert.icon = icon }
        alert.informativeText = ko
            ? "사진 \(photoCount)장에 넣을 정보를 고르세요. 결과는 원본 옆 framed 폴더에 저장돼요."
            : "Choose what to print on \(photoCount) photo(s). Results go to a \"framed\" folder next to them."
        alert.accessoryView = container
        alert.addButton(withTitle: ko ? "만들기" : "Make")
        alert.addButton(withTitle: ko ? "취소" : "Cancel")
        let answer = withExtendedLifetime(handler) { alert.runModal() }
        guard answer == .alertFirstButtonReturn else { return nil }

        let style = Frame.Style(fields: boxes.filter { $0.1.state == .on }.map(\.0),
                                size: Frame.Size.allCases[max(0, sizes.indexOfSelectedItem)],
                                outline: outline.state == .on)
        Settings.style = style
        return style
    }

    static func error(_ message: String) {
        prepareApp()
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = "QuickFramer"
        alert.informativeText = message
        alert.runModal()
    }
}

/// Target for the checkboxes; NSButton holds its target weakly.
final class PreviewUpdater: NSObject {
    var update: () -> Void = {}
    @objc func changed() { update() }
}

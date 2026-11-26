import AppKit
import SwiftUI
import UniformTypeIdentifiers

enum WorkspaceViewMode: String, CaseIterable, Identifiable {
    case split = "Split"
    case editorOnly = "Editor"
    case previewOnly = "Preview"

    var id: String { rawValue }
}

struct ContentView: View {
    @ObservedObject var document: DiagramDocument
    @ObservedObject var engine: MermaidEngineController

    @State private var viewMode: WorkspaceViewMode = .split
    @State private var showInspector: Bool = true
    @State private var showExportSheet: Bool = false
    @State private var clipboardDPI: ExportDPI = .dpi300

    private var lineCount: Int {
        document.code.isEmpty ? 0 : document.code.components(separatedBy: .newlines).count
    }

    var body: some View {
        VStack(spacing: 0) {
            mainWorkspace
            Divider()
            statusBar
        }
        .frame(minWidth: 960, minHeight: 620)
        .navigationTitle(document.documentTitle)
        .toolbar { toolbarContent }
        .sheet(isPresented: $showExportSheet) {
            ExportSheet(document: document, engine: engine)
        }
        .onDrop(of: [.fileURL], isTargeted: nil) { providers in
            handleFileDrop(providers)
        }
        .onChange(of: document.code) { _, _ in
            if document.liveRenderEnabled {
                engine.scheduleRender(immediate: false)
            }
        }
        .onChange(of: document.mermaidTheme) { _, _ in
            engine.scheduleRender(immediate: true)
        }
        .onChange(of: document.mermaidLook) { _, _ in
            engine.scheduleRender(immediate: true)
        }
        .onChange(of: document.flowchartCurve) { _, _ in
            engine.scheduleRender(immediate: true)
        }
        .onChange(of: document.styleSignature) { _, _ in
            engine.scheduleRender(immediate: true)
        }
        .onChange(of: document.previewBackground) { _, _ in
            engine.updatePreviewBackground()
        }
        .onChange(of: document.customBackgroundColor) { _, _ in
            engine.updatePreviewBackground()
        }
        .onChange(of: document.showTransparencyGrid) { _, _ in
            engine.updatePreviewBackground()
        }
        .onChange(of: document.exportPadding) { _, _ in
            engine.updateDiagramPadding()
        }
        .onReceive(NotificationCenter.default.publisher(for: .openExportSheet)) { _ in
            showExportSheet = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .copyDiagramWithDPI)) { notif in
            let dpi = (notif.object as? ExportDPI) ?? clipboardDPI
            Task { await copyDiagramToClipboard(dpi: dpi) }
        }
        .onReceive(NotificationCenter.default.publisher(for: .copySVGToClipboard)) { _ in
            Task { await copySVGToClipboard() }
        }
    }

    @ViewBuilder
    private var mainWorkspace: some View {
        HStack(spacing: 0) {
            HSplitView {
                if viewMode != .previewOnly {
                    editorPane
                        .frame(minWidth: 280, idealWidth: 440)
                }
                if viewMode != .editorOnly {
                    previewPane
                        .frame(minWidth: 320, idealWidth: 560)
                }
            }

            if showInspector {
                Divider()
                InspectorView(document: document, engine: engine)
            }
        }
    }

    private var editorPane: some View {
        VStack(spacing: 0) {
            PlainCodeEditorView(
                text: $document.code,
                pendingSnippet: $document.pendingSnippet,
                fontSize: document.editorFontSize,
                colorScheme: document.editorColorScheme
            )

            if let errorMsg = document.syntaxError {
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                        .padding(.top, 1)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(document.syntaxErrorLine.map { "Syntax error on line \($0)" } ?? "Mermaid syntax error")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.red)
                        Text(errorMsg)
                            .font(.caption2.monospaced())
                            .foregroundColor(.primary)
                            .lineLimit(3)
                            .textSelection(.enabled)
                    }
                    Spacer()
                }
                .padding(10)
                .background(Color.red.opacity(0.10))
                .overlay(Rectangle().frame(height: 1).foregroundColor(Color.red.opacity(0.3)), alignment: .top)
            }
        }
    }

    private var previewPane: some View {
        ZStack {
            MermaidWebView(document: document, engine: engine)

            VStack {
                if let toast = document.statusToast {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text(toast)
                            .font(.caption.weight(.medium))
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.regularMaterial, in: Capsule())
                    .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer()

                HStack {
                    Spacer()
                    HStack(spacing: 4) {
                        Button { engine.zoomOut() } label: {
                            Image(systemName: "minus.magnifyingglass")
                        }
                        .help("Zoom Out (⌘-)")

                        Button { engine.resetZoom() } label: {
                            Text("\(Int(round(document.currentZoom * 100)))%")
                                .font(.caption.monospacedDigit())
                                .frame(minWidth: 42)
                        }
                        .help("Reset zoom to 100% (⌘0)")

                        Button { engine.zoomIn() } label: {
                            Image(systemName: "plus.magnifyingglass")
                        }
                        .help("Zoom In (⌘+)")

                        Divider().frame(height: 14)

                        Button { engine.centerDiagram() } label: {
                            Image(systemName: "scope")
                        }
                        .help("Center diagram")

                        Button { engine.fitToView() } label: {
                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                        }
                        .help("Fit diagram to view")

                        Divider().frame(height: 14)

                        Button { engine.deleteSelectedNode() } label: {
                            Image(systemName: "trash")
                                .foregroundColor(engine.selectedNodeID == nil ? .secondary : .red)
                        }
                        .disabled(engine.selectedNodeID == nil)
                        .help(engine.selectedNodeID == nil
                              ? "Select a diagram element to delete it"
                              : "Delete \(engine.selectedNodeLabel ?? engine.selectedNodeID ?? "element") (Delete)")
                    }
                    .buttonStyle(.borderless)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.regularMaterial, in: Capsule())
                    .shadow(color: .black.opacity(0.10), radius: 5, y: 2)
                    .padding(12)
                }
            }
        }
    }

    private var statusBar: some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                Circle()
                    .fill(document.syntaxError == nil ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                Text(document.syntaxError == nil ? "Valid Mermaid" : "Syntax Error")
                    .font(.caption)
                    .foregroundColor(document.syntaxError == nil ? .secondary : .red)
            }

            Divider().frame(height: 12)

            if document.svgSize.width > 0 {
                Text("\(Int(document.svgSize.width)) × \(Int(document.svgSize.height)) pt")
                    .font(.caption.monospacedDigit())
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text("\(lineCount) lines  •  \(document.code.count) characters")
                .font(.caption.monospacedDigit())
                .foregroundColor(.secondary)

            if let selected = engine.selectedNodeLabel {
                Divider().frame(height: 12)
                Text("Selected: \(selected)")
                    .font(.caption)
                    .foregroundColor(.accentColor)
                    .lineLimit(1)
            }

            Divider().frame(height: 12)

            Text("Zoom \(Int(round(document.currentZoom * 100)))%")
                .font(.caption.monospacedDigit())
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button {
                document.newDocument()
            } label: {
                Label("New", systemImage: "doc.badge.plus")
            }
            .help("New diagram (⌘N)")

            Button {
                document.openDocument()
            } label: {
                Label("Open", systemImage: "folder")
            }
            .help("Open .mermaid.txt file (⌘O)")

            Button {
                document.saveDocument()
            } label: {
                Label("Save", systemImage: "square.and.arrow.down")
            }
            .help("Save diagram as .mermaid.txt (⌘S)")

            Menu {
                ForEach(groupedCategories, id: \.self) { category in
                    Section(category) {
                        ForEach(MermaidLibrary.templates.filter { $0.category == category }) { tpl in
                            Button {
                                document.applyTemplate(tpl)
                            } label: {
                                Label(tpl.name, systemImage: tpl.icon)
                            }
                        }
                    }
                }
            } label: {
                Label("Templates", systemImage: "square.grid.2x2")
            }
            .help("Load a Mermaid diagram template")
        }

        ToolbarItem(placement: .principal) {
            Picker("View Mode", selection: $viewMode) {
                ForEach(WorkspaceViewMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(width: 250)
        }

        ToolbarItemGroup(placement: .primaryAction) {
            if !document.liveRenderEnabled {
                Button {
                    engine.scheduleRender(immediate: true)
                } label: {
                    Label("Render", systemImage: "play.fill")
                }
                .help("Render now (⌘R)")
            }

            Menu {
                ForEach(ExportDPI.allCases) { dpi in
                    Button("Copy image at \(dpi.rawValue) DPI") {
                        clipboardDPI = dpi
                        Task { await copyDiagramToClipboard(dpi: dpi) }
                    }
                }
                Divider()
                Button("Copy SVG Code") {
                    Task { await copySVGToClipboard() }
                }
            } label: {
                Label("Copy", systemImage: "doc.on.clipboard")
            } primaryAction: {
                Task { await copyDiagramToClipboard(dpi: clipboardDPI) }
            }
            .help("Copy figure to clipboard (⇧⌘C)")
            .disabled(document.svgSize.width <= 0)

            Button {
                showExportSheet = true
            } label: {
                Label("Export…", systemImage: "square.and.arrow.up")
            }
            .help("Export a high-resolution PNG, TIFF, or JPEG figure (⇧⌘E)")
            .disabled(document.svgSize.width <= 0)

            Button {
                withAnimation(.easeInOut(duration: 0.15)) {
                    showInspector.toggle()
                }
            } label: {
                Label("Inspector", systemImage: "sidebar.right")
            }
            .help("Show or hide the inspector")
        }
    }

    private var groupedCategories: [String] {
        var seen = Set<String>()
        return MermaidLibrary.templates.compactMap { tpl in
            if seen.insert(tpl.category).inserted {
                return tpl.category
            }
            return nil
        }
    }

    private func copyDiagramToClipboard(dpi: ExportDPI) async {
        guard document.svgSize.width > 0 else { return }
        do {
            let png = try await engine.rasterizeDiagram(
                dpi: dpi,
                backgroundHex: document.effectiveExportBackgroundHex,
                padding: document.exportPadding
            )
            try ImageExporter.copyImageToClipboard(pngData: png, dpi: dpi)
            document.showToast("Copied to clipboard (\(dpi.rawValue) DPI)")
        } catch {
            document.presentAlert(title: "Copy Failed", message: error.localizedDescription)
        }
    }

    private func copySVGToClipboard() async {
        guard document.svgSize.width > 0 else { return }
        do {
            let data = try await engine.exportSVGData(padding: document.exportPadding)
            guard let svg = String(data: data, encoding: .utf8) else { return }
            let pb = NSPasteboard.general
            pb.clearContents()
            pb.setString(svg, forType: .string)
            document.showToast("SVG copied to clipboard")
        } catch {
            document.presentAlert(title: "Copy Failed", message: error.localizedDescription)
        }
    }

    private func handleFileDrop(_ providers: [NSItemProvider]) -> Bool {
        guard let provider = providers.first else { return false }
        provider.loadItem(forTypeIdentifier: UTType.fileURL.identifier, options: nil) { item, _ in
            guard let data = item as? Data,
                  let url = URL(dataRepresentation: data, relativeTo: nil) else { return }
            Task { @MainActor in
                if document.confirmDiscardIfNeeded() {
                    document.load(from: url)
                }
            }
        }
        return true
    }
}

import AppKit
import SwiftUI

extension Notification.Name {
    static let openExportSheet = Notification.Name("MermaidStudio.openExportSheet")
    static let copyDiagramWithDPI = Notification.Name("MermaidStudio.copyDiagramWithDPI")
    static let copySVGToClipboard = Notification.Name("MermaidStudio.copySVGToClipboard")
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    weak var document: DiagramDocument?
    private var pendingURLs: [URL] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let doc = document else { return .terminateNow }
        return doc.confirmDiscardIfNeeded() ? .terminateNow : .terminateCancel
    }

    func setDocument(_ document: DiagramDocument) {
        self.document = document
        if !pendingURLs.isEmpty {
            let urls = pendingURLs
            pendingURLs.removeAll()
            if document.confirmDiscardIfNeeded(), let url = urls.first {
                document.load(from: url)
            }
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard let doc = document else {
            pendingURLs = urls
            return
        }
        if doc.confirmDiscardIfNeeded(), let url = urls.first {
            doc.load(from: url)
        }
    }
}

@main
struct MermaidStudioApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var document = DiagramDocument()
    @StateObject private var engine = MermaidEngineController()

    var body: some Scene {
        WindowGroup {
            ContentView(document: document, engine: engine)
                .onAppear {
                    appDelegate.setDocument(document)
                }
        }
        .windowToolbarStyle(.unified)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Diagram") {
                    document.newDocument()
                }
                .keyboardShortcut("n", modifiers: .command)

                Button("Open…") {
                    document.openDocument()
                }
                .keyboardShortcut("o", modifiers: .command)

                Divider()

                Button("Save") {
                    document.saveDocument()
                }
                .keyboardShortcut("s", modifiers: .command)

                Button("Save As (.mermaid.txt)…") {
                    document.saveDocumentAs()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])

                Divider()

                Button("Export Figure (PNG / TIFF / JPEG)…") {
                    NotificationCenter.default.post(name: .openExportSheet, object: nil)
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
            }

            CommandMenu("Diagram") {
                Button("Render Now") {
                    engine.scheduleRender(immediate: true)
                }
                .keyboardShortcut("r", modifiers: .command)

                Divider()

                Button("Delete Selected Element") {
                    engine.deleteSelectedNode()
                }
                .disabled(engine.selectedNodeID == nil)

                Divider()

                Button("Zoom In") {
                    engine.zoomIn()
                }
                .keyboardShortcut("+", modifiers: .command)

                Button("Zoom Out") {
                    engine.zoomOut()
                }
                .keyboardShortcut("-", modifiers: .command)

                Button("Actual Size (100%)") {
                    engine.resetZoom()
                }
                .keyboardShortcut("0", modifiers: .command)

                Button("Fit to Window") {
                    engine.fitToView()
                }
                .keyboardShortcut("9", modifiers: .command)

                Divider()

                Menu("Copy Figure to Clipboard") {
                    ForEach(ExportDPI.allCases) { dpi in
                        Button("\(dpi.rawValue) DPI") {
                            NotificationCenter.default.post(name: .copyDiagramWithDPI, object: dpi)
                        }
                    }
                }

                Button("Copy Figure (300 DPI)") {
                    NotificationCenter.default.post(name: .copyDiagramWithDPI, object: ExportDPI.dpi300)
                }
                .keyboardShortcut("c", modifiers: [.command, .shift])

                Button("Copy SVG Code") {
                    NotificationCenter.default.post(name: .copySVGToClipboard, object: nil)
                }
            }
        }
    }
}

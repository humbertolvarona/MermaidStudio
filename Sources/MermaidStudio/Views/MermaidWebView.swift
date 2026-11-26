import Combine
import Foundation
import SwiftUI
import WebKit

@MainActor
final class MermaidEngineController: NSObject, ObservableObject, WKScriptMessageHandler {
    weak var webView: WKWebView?
    weak var document: DiagramDocument?

    private var isReady = false
    private var renderWorkItem: DispatchWorkItem?
    private var paddingWorkItem: DispatchWorkItem?
    private var lastAppliedPadding: Double?
    @Published var selectedNodeID: String?
    @Published var selectedNodeLabel: String?
    private var pendingExports: [String: CheckedContinuation<Data, Error>] = [:]
    private var pendingSVGExports: [String: CheckedContinuation<Data, Error>] = [:]

    func attach(webView: WKWebView, document: DiagramDocument) {
        self.webView = webView
        self.document = document
    }

    func scheduleRender(immediate: Bool = false) {
        renderWorkItem?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.performRender()
        }
        renderWorkItem = work
        if immediate {
            work.perform()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18, execute: work)
        }
    }

    func performRender() {
        guard isReady, let webView = webView, let doc = document else { return }

        let config: [String: Any] = [
            "theme": doc.mermaidTheme.mermaidThemeName,
            "themeVariables": doc.mermaidTheme.themeVariables,
            "look": doc.mermaidLook.rawValue,
            "curve": doc.flowchartCurve.rawValue,
            "fontFamily": doc.diagramFontFamily.cssFamily,
            "fontSize": doc.diagramFontSize,
            "fontWeight": doc.diagramFontBold ? "700" : "400",
            "fontStyle": doc.diagramFontItalic ? "italic" : "normal",
            "fontColor": doc.diagramFontColorHex,
            "elementLineStyle": doc.elementLineStyle.rawValue,
            "elementLineWidth": doc.elementLineWidth,
            "elementLineColor": doc.elementLineColorHex,
            "connectorLineStyle": doc.connectorLineStyle.rawValue,
            "connectorLineWidth": doc.connectorLineWidth,
            "connectorLineColor": doc.connectorLineColorHex,
            "arrowheadStyle": doc.arrowheadStyle.rawValue
        ]

        guard let codeData = try? JSONSerialization.data(withJSONObject: doc.code, options: .fragmentsAllowed),
              let codeLiteral = String(data: codeData, encoding: .utf8),
              let configData = try? JSONSerialization.data(withJSONObject: config, options: []),
              let configLiteral = String(data: configData, encoding: .utf8) else {
            return
        }

        let js = "window.renderMermaid(\(codeLiteral), \(configLiteral));"
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    func updatePreviewBackground() {
        guard isReady, let webView = webView, let doc = document else { return }
        let mode = doc.previewBackground.rawValue
        let hex = doc.customBackgroundHex
        let grid = doc.showTransparencyGrid ? "true" : "false"
        let js = "window.setPreviewBackground('\(mode)', '\(hex)', \(grid));"
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    func updateDiagramPadding(immediate: Bool = false) {
        paddingWorkItem?.cancel()
        guard isReady, webView != nil else { return }
        let value = document?.exportPadding ?? 24
        if lastAppliedPadding == value { return }

        let work = DispatchWorkItem { [weak self] in
            guard let self, self.isReady, let webView = self.webView else { return }
            webView.evaluateJavaScript("window.setDiagramPadding(\(value));",
                                       completionHandler: nil)
            self.lastAppliedPadding = value
        }
        paddingWorkItem = work
        if immediate {
            work.perform()
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.09, execute: work)
        }
    }

    func zoomIn() { webView?.evaluateJavaScript("window.zoomIn();", completionHandler: nil) }
    func zoomOut() { webView?.evaluateJavaScript("window.zoomOut();", completionHandler: nil) }
    func resetZoom() { webView?.evaluateJavaScript("window.resetZoom();", completionHandler: nil) }
    func fitToView() { webView?.evaluateJavaScript("window.fitToView();", completionHandler: nil) }
    func centerDiagram() { webView?.evaluateJavaScript("window.centerDiagram(false, true);", completionHandler: nil) }
    func deleteSelectedNode() { webView?.evaluateJavaScript("window.deleteSelectedNode();", completionHandler: nil) }

    func rasterizeDiagram(dpi: ExportDPI, backgroundHex: String, padding: Double) async throws -> Data {
        guard isReady, let webView = webView else {
            throw ExportError.encodingFailed("The rendering engine is not ready yet.")
        }

        let requestId = UUID().uuidString
        return try await withCheckedThrowingContinuation { continuation in
            pendingExports[requestId] = continuation
            let escapedBg = backgroundHex.replacingOccurrences(of: "'", with: "")
            let js = "window.exportRaster(\(dpi.rawValue), '\(escapedBg)', \(padding), '\(requestId)');"
            webView.evaluateJavaScript(js) { _, error in
                if let error = error {
                    if let cont = self.pendingExports.removeValue(forKey: requestId) {
                        cont.resume(throwing: error)
                    }
                }
            }
        }
    }

    func exportSVGData(padding: Double) async throws -> Data {
        guard isReady, let webView = webView else {
            throw ExportError.encodingFailed("The rendering engine is not ready yet.")
        }

        let requestId = UUID().uuidString
        return try await withCheckedThrowingContinuation { continuation in
            pendingSVGExports[requestId] = continuation
            webView.evaluateJavaScript("window.exportSVG(\(padding), '\(requestId)');") { _, error in
                if let error = error {
                    if let cont = self.pendingSVGExports.removeValue(forKey: requestId) {
                        cont.resume(throwing: error)
                    }
                }
            }
        }
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == "mermaidBridge",
              let body = message.body as? [String: Any],
              let type = body["type"] as? String else { return }

        handleBridgeMessage(type: type, body: body)
    }

    private func handleBridgeMessage(type: String, body: [String: Any]) {
        switch type {
        case "ready":
            isReady = true
            lastAppliedPadding = nil
            updatePreviewBackground()
            updateDiagramPadding(immediate: true)
            performRender()

        case "rendered":
            let w = (body["width"] as? NSNumber)?.doubleValue ?? 0
            let h = (body["height"] as? NSNumber)?.doubleValue ?? 0
            let svg = body["svg"] as? String ?? ""
            document?.svgSize = CGSize(width: w, height: h)
            document?.currentSVG = svg
            document?.syntaxError = nil
            document?.syntaxErrorLine = nil

        case "error":
            let msg = body["message"] as? String ?? "Mermaid syntax error"
            let line = (body["line"] as? NSNumber)?.intValue
            document?.syntaxError = msg
            document?.syntaxErrorLine = line

        case "zoomChanged":
            if let z = (body["zoom"] as? NSNumber)?.doubleValue {
                document?.currentZoom = z
            }

        case "selectionChanged":
            selectedNodeID = body["id"] as? String
            selectedNodeLabel = body["label"] as? String

        case "deleteNode":
            guard let id = body["id"] as? String else { return }
            let label = body["label"] as? String
            if document?.deleteNode(id: id, label: label) == true {
                selectedNodeID = nil
                selectedNodeLabel = nil
                scheduleRender(immediate: true)
            }

        case "exportReady":
            guard let requestId = body["requestId"] as? String,
                  let cont = pendingExports.removeValue(forKey: requestId) else { return }
            if let base64 = body["base64"] as? String,
               let data = Data(base64Encoded: base64) {
                cont.resume(returning: data)
            } else {
                cont.resume(throwing: ExportError.invalidImageData)
            }

        case "exportError":
            guard let requestId = body["requestId"] as? String,
                  let cont = pendingExports.removeValue(forKey: requestId) else { return }
            let msg = body["message"] as? String ?? "Unknown error"
            cont.resume(throwing: ExportError.encodingFailed(msg))

        case "svgExportReady":
            guard let requestId = body["requestId"] as? String,
                  let cont = pendingSVGExports.removeValue(forKey: requestId) else { return }
            if let base64 = body["base64"] as? String,
               let data = Data(base64Encoded: base64) {
                cont.resume(returning: data)
            } else {
                cont.resume(throwing: ExportError.invalidImageData)
            }

        case "svgExportError":
            guard let requestId = body["requestId"] as? String,
                  let cont = pendingSVGExports.removeValue(forKey: requestId) else { return }
            let msg = body["message"] as? String ?? "Unknown error"
            cont.resume(throwing: ExportError.encodingFailed(msg))

        default:
            break
        }
    }
}

struct MermaidWebView: NSViewRepresentable {
    @ObservedObject var document: DiagramDocument
    @ObservedObject var engine: MermaidEngineController

    func makeNSView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let contentController = WKUserContentController()
        contentController.add(engine, name: "mermaidBridge")
        config.userContentController = contentController
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.setValue(false, forKey: "drawsBackground")

        engine.attach(webView: webView, document: document)

        if let htmlURL = resolveHostHTMLURL() {
            webView.loadFileURL(htmlURL, allowingReadAccessTo: htmlURL.deletingLastPathComponent())
        }

        return webView
    }

    func updateNSView(_ webView: WKWebView, context: Context) {
    }

    private func resolveHostHTMLURL() -> URL? {
        if let bundled = Bundle.main.url(forResource: "mermaid_host", withExtension: "html") {
            return bundled
        }
        let local = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
            .appendingPathComponent("Resources/mermaid_host.html")
        if FileManager.default.fileExists(atPath: local.path) {
            return local
        }
        return nil
    }
}

import AppKit
import Combine
import SwiftUI
import UniformTypeIdentifiers

enum MermaidTheme: String, CaseIterable, Identifiable {
    case `default` = "default"
    case neutral = "neutral"
    case dark = "dark"
    case forest = "forest"
    case base = "base"
    case neo = "neo"
    case neoDark = "neo-dark"
    case redux = "redux"
    case reduxDark = "redux-dark"
    case reduxColor = "redux-color"
    case reduxDarkColor = "redux-dark-color"
    case ocean = "ocean"
    case oceanDark = "ocean-dark"
    case sunset = "sunset"
    case lavender = "lavender"
    case rose = "rose"
    case midnight = "midnight"
    case amber = "amber"
    case mint = "mint"
    case cherry = "cherry"
    case slate = "slate"
    case cocoa = "cocoa"
    case arctic = "arctic"
    case grape = "grape"
    case emerald = "emerald"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .default: return "Default"
        case .neutral: return "Neutral"
        case .dark: return "Dark"
        case .forest: return "Forest"
        case .base: return "Base"
        case .neo: return "Neo"
        case .neoDark: return "Neo Dark"
        case .redux: return "Redux"
        case .reduxDark: return "Redux Dark"
        case .reduxColor: return "Redux Color"
        case .reduxDarkColor: return "Redux Dark Color"
        case .ocean: return "Ocean"
        case .oceanDark: return "Ocean Dark"
        case .sunset: return "Sunset"
        case .lavender: return "Lavender"
        case .rose: return "Rose"
        case .midnight: return "Midnight"
        case .amber: return "Amber"
        case .mint: return "Mint"
        case .cherry: return "Cherry"
        case .slate: return "Slate"
        case .cocoa: return "Cocoa"
        case .arctic: return "Arctic"
        case .grape: return "Grape"
        case .emerald: return "Emerald"
        }
    }

    var mermaidThemeName: String {
        themeVariables.isEmpty ? rawValue : "base"
    }

    var themeVariables: [String: String] {
        switch self {
        case .ocean:
            return Self.variables(background: "#FFFFFF", primary: "#E3F2FD", primaryText: "#0D47A1", primaryBorder: "#1565C0", secondary: "#BBDEFB", tertiary: "#90CAF9", line: "#1976D2", cluster: "#E1F5FE", clusterBorder: "#0288D1", title: "#0D47A1", edgeLabel: "#FFFFFF", text: "#0D47A1")
        case .oceanDark:
            return Self.variables(background: "#0B1E30", primary: "#0D2B45", primaryText: "#E3F2FD", primaryBorder: "#42A5F5", secondary: "#14375A", tertiary: "#1E4976", line: "#64B5F6", cluster: "#102A43", clusterBorder: "#2196F3", title: "#E3F2FD", edgeLabel: "#0B1E30", text: "#E3F2FD")
        case .sunset:
            return Self.variables(background: "#FFFFFF", primary: "#FFE0B2", primaryText: "#BF360C", primaryBorder: "#E65100", secondary: "#FFCC80", tertiary: "#FFAB91", line: "#F57C00", cluster: "#FFF3E0", clusterBorder: "#F57C00", title: "#BF360C", edgeLabel: "#FFFFFF", text: "#BF360C")
        case .lavender:
            return Self.variables(background: "#FAFAFF", primary: "#EDE7F6", primaryText: "#4527A0", primaryBorder: "#5E35B1", secondary: "#D1C4E9", tertiary: "#B39DDB", line: "#7E57C2", cluster: "#F3E5F5", clusterBorder: "#7E57C2", title: "#4527A0", edgeLabel: "#FFFFFF", text: "#4527A0")
        case .rose:
            return Self.variables(background: "#FFF5F8", primary: "#FCE4EC", primaryText: "#880E4F", primaryBorder: "#AD1457", secondary: "#F8BBD0", tertiary: "#F48FB1", line: "#D81B60", cluster: "#FCE4EC", clusterBorder: "#D81B60", title: "#880E4F", edgeLabel: "#FFFFFF", text: "#880E4F")
        case .midnight:
            return Self.variables(background: "#0A0E27", primary: "#1A237E", primaryText: "#E8EAF6", primaryBorder: "#3F51B5", secondary: "#283593", tertiary: "#3949AB", line: "#7986CB", cluster: "#121A4A", clusterBorder: "#5C6BC0", title: "#E8EAF6", edgeLabel: "#0A0E27", text: "#E8EAF6")
        case .amber:
            return Self.variables(background: "#FFFDF7", primary: "#FFF8E1", primaryText: "#E65100", primaryBorder: "#F9A825", secondary: "#FFECB3", tertiary: "#FFD54F", line: "#F57F17", cluster: "#FFF8E1", clusterBorder: "#F57F17", title: "#E65100", edgeLabel: "#FFFFFF", text: "#E65100")
        case .mint:
            return Self.variables(background: "#F5FFFE", primary: "#E0F2F1", primaryText: "#004D40", primaryBorder: "#00796B", secondary: "#B2DFDB", tertiary: "#80CBC4", line: "#00897B", cluster: "#E0F2F1", clusterBorder: "#00897B", title: "#004D40", edgeLabel: "#FFFFFF", text: "#004D40")
        case .cherry:
            return Self.variables(background: "#FFF7F7", primary: "#FFEBEE", primaryText: "#B71C1C", primaryBorder: "#C62828", secondary: "#FFCDD2", tertiary: "#EF9A9A", line: "#D32F2F", cluster: "#FFEBEE", clusterBorder: "#D32F2F", title: "#B71C1C", edgeLabel: "#FFFFFF", text: "#B71C1C")
        case .slate:
            return Self.variables(background: "#FAFCFD", primary: "#ECEFF1", primaryText: "#263238", primaryBorder: "#546E7A", secondary: "#CFD8DC", tertiary: "#B0BEC5", line: "#607D8B", cluster: "#ECEFF1", clusterBorder: "#607D8B", title: "#263238", edgeLabel: "#FFFFFF", text: "#263238")
        case .cocoa:
            return Self.variables(background: "#FFFBF9", primary: "#EFEBE9", primaryText: "#3E2723", primaryBorder: "#6D4C41", secondary: "#D7CCC8", tertiary: "#BCAAA4", line: "#795548", cluster: "#EFEBE9", clusterBorder: "#795548", title: "#3E2723", edgeLabel: "#FFFFFF", text: "#3E2723")
        case .arctic:
            return Self.variables(background: "#F7FEFF", primary: "#E0F7FA", primaryText: "#006064", primaryBorder: "#00838F", secondary: "#B2EBF2", tertiary: "#80DEEA", line: "#00ACC1", cluster: "#E0F7FA", clusterBorder: "#00ACC1", title: "#006064", edgeLabel: "#FFFFFF", text: "#006064")
        case .grape:
            return Self.variables(background: "#1A0E2E", primary: "#2E1A47", primaryText: "#EDE7F6", primaryBorder: "#8E24AA", secondary: "#4A148C", tertiary: "#6A1B9A", line: "#AB47BC", cluster: "#25143B", clusterBorder: "#8E24AA", title: "#EDE7F6", edgeLabel: "#1A0E2E", text: "#EDE7F6")
        case .emerald:
            return Self.variables(background: "#F6FFF7", primary: "#E8F5E9", primaryText: "#1B5E20", primaryBorder: "#2E7D32", secondary: "#C8E6C9", tertiary: "#A5D6A7", line: "#388E3C", cluster: "#E8F5E9", clusterBorder: "#388E3C", title: "#1B5E20", edgeLabel: "#FFFFFF", text: "#1B5E20")
        default:
            return [:]
        }
    }

    private static func variables(
        background: String,
        primary: String,
        primaryText: String,
        primaryBorder: String,
        secondary: String,
        tertiary: String,
        line: String,
        cluster: String,
        clusterBorder: String,
        title: String,
        edgeLabel: String,
        text: String
    ) -> [String: String] {
        [
            "background": background,
            "primaryColor": primary,
            "primaryTextColor": primaryText,
            "primaryBorderColor": primaryBorder,
            "secondaryColor": secondary,
            "tertiaryColor": tertiary,
            "lineColor": line,
            "textColor": text,
            "mainBkg": primary,
            "nodeBorder": primaryBorder,
            "nodeTextColor": primaryText,
            "clusterBkg": cluster,
            "clusterBorder": clusterBorder,
            "defaultLinkColor": line,
            "titleColor": title,
            "edgeLabelBackground": edgeLabel
        ]
    }
}

enum MermaidLook: String, CaseIterable, Identifiable {
    case classic = "classic"
    case handDrawn = "handDrawn"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .classic: return "Classic"
        case .handDrawn: return "Hand-Drawn"
        }
    }
}

enum FlowchartCurve: String, CaseIterable, Identifiable {
    case basis = "basis"
    case linear = "linear"
    case cardinal = "cardinal"
    case stepAfter = "stepAfter"
    case stepBefore = "stepBefore"
    case monotoneX = "monotoneX"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .basis: return "Smooth (Basis)"
        case .linear: return "Straight (Linear)"
        case .cardinal: return "Cardinal"
        case .stepAfter: return "Step (After)"
        case .stepBefore: return "Step (Before)"
        case .monotoneX: return "Monotone X"
        }
    }
}

enum DiagramFontFamily: String, CaseIterable, Identifiable {
    case themeDefault = "theme-default"
    case system
    case helvetica
    case arial
    case verdana
    case trebuchet
    case georgia
    case times
    case courier
    case monospace

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .themeDefault: return "Theme Default"
        case .system: return "System"
        case .helvetica: return "Helvetica"
        case .arial: return "Arial"
        case .verdana: return "Verdana"
        case .trebuchet: return "Trebuchet MS"
        case .georgia: return "Georgia"
        case .times: return "Times New Roman"
        case .courier: return "Courier New"
        case .monospace: return "Monospace"
        }
    }

    var cssFamily: String {
        switch self {
        case .themeDefault: return ""
        case .system: return "-apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif"
        case .helvetica: return "Helvetica, Arial, sans-serif"
        case .arial: return "Arial, Helvetica, sans-serif"
        case .verdana: return "Verdana, Geneva, sans-serif"
        case .trebuchet: return "'Trebuchet MS', Helvetica, sans-serif"
        case .georgia: return "Georgia, 'Times New Roman', serif"
        case .times: return "'Times New Roman', Times, serif"
        case .courier: return "'Courier New', Courier, monospace"
        case .monospace: return "'SF Mono', 'Menlo', 'Consolas', monospace"
        }
    }
}

enum DiagramLineStyle: String, CaseIterable, Identifiable {
    case solid
    case dashed
    case dotted

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .solid: return "Solid"
        case .dashed: return "Dashed"
        case .dotted: return "Dotted"
        }
    }

    var dashArray: String {
        switch self {
        case .solid: return "none"
        case .dashed: return "8 5"
        case .dotted: return "2 4"
        }
    }
}

enum ArrowheadStyle: String, CaseIterable, Identifiable {
    case point
    case circle
    case cross
    case diamond
    case bar
    case doubleBar
    case dot
    case square
    case vee
    case triangleOutline
    case aggregation
    case composition
    case dependency
    case generalization = "extension"
    case lollipop
    case oneOrMore
    case onlyOne
    case requirementArrow
    case zeroOrMore
    case zeroOrOne
    case barb
    case none

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .point: return "Point"
        case .circle: return "Circle"
        case .cross: return "Cross"
        case .diamond: return "Diamond"
        case .bar: return "Bar"
        case .doubleBar: return "Double Bar"
        case .dot: return "Dot"
        case .square: return "Square"
        case .vee: return "Vee"
        case .triangleOutline: return "Open Triangle"
        case .aggregation: return "Aggregation"
        case .composition: return "Composition"
        case .dependency: return "Dependency"
        case .generalization: return "Extension"
        case .lollipop: return "Lollipop"
        case .oneOrMore: return "One or More"
        case .onlyOne: return "Only One"
        case .requirementArrow: return "Requirement"
        case .zeroOrMore: return "Zero or More"
        case .zeroOrOne: return "Zero or One"
        case .barb: return "Barb"
        case .none: return "None (Line)"
        }
    }

    var markerName: String {
        self == .none ? "" : rawValue
    }
}

enum PreviewBackgroundMode: String, CaseIterable, Identifiable {
    case transparent = "transparent"
    case white = "white"
    case dark = "dark"
    case custom = "custom"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .transparent: return "Transparent"
        case .white: return "White"
        case .dark: return "Dark"
        case .custom: return "Custom"
        }
    }
}

enum EditorColorScheme: String, CaseIterable, Identifiable {
    case system = "system"
    case light = "light"
    case dark = "dark"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .system: return "Auto (System)"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

@MainActor
final class DiagramDocument: ObservableObject {
    @Published var code: String = MermaidLibrary.defaultCode {
        didSet {
            if code != savedCode {
                isDirty = true
            }
        }
    }
    @Published var fileURL: URL? = nil
    @Published var isDirty: Bool = false

    @Published var mermaidTheme: MermaidTheme = .default
    @Published var mermaidLook: MermaidLook = .classic
    @Published var flowchartCurve: FlowchartCurve = .basis
    @Published var previewBackground: PreviewBackgroundMode = .transparent
    @Published var customBackgroundColor: Color = .white
    @Published var showTransparencyGrid: Bool = true
    @Published var exportPadding: Double = 24

    @Published var diagramFontFamily: DiagramFontFamily = .themeDefault
    @Published var diagramFontSize: Double = 16
    @Published var diagramFontBold: Bool = false
    @Published var diagramFontItalic: Bool = false
    @Published var diagramFontColor: Color? = nil

    @Published var elementLineStyle: DiagramLineStyle = .solid
    @Published var elementLineWidth: Double = 1
    @Published var elementLineColor: Color? = nil
    @Published var connectorLineStyle: DiagramLineStyle = .solid
    @Published var connectorLineWidth: Double = 1
    @Published var connectorLineColor: Color? = nil
    @Published var arrowheadStyle: ArrowheadStyle = .point

    @Published var editorFontSize: Double = 13.5
    @Published var editorColorScheme: EditorColorScheme = .system
    @Published var liveRenderEnabled: Bool = true

    @Published var svgSize: CGSize = .zero
    @Published var currentSVG: String = ""
    @Published var syntaxError: String? = nil
    @Published var syntaxErrorLine: Int? = nil
    @Published var currentZoom: Double = 1.0
    @Published var statusToast: String? = nil

    @Published var pendingSnippet: String? = nil

    private var savedCode: String = MermaidLibrary.defaultCode

    var documentTitle: String {
        let name = fileURL?.lastPathComponent ?? "Untitled.mermaid.txt"
        return isDirty ? "\(name) — Edited" : name
    }

    var customBackgroundHex: String { Self.hexString(from: customBackgroundColor) }

    static func hexString(from color: Color) -> String {
        let nsColor = NSColor(color).usingColorSpace(.sRGB) ?? .white
        let r = Int(round(nsColor.redComponent * 255))
        let g = Int(round(nsColor.greenComponent * 255))
        let b = Int(round(nsColor.blueComponent * 255))
        return String(format: "#%02X%02X%02X", r, g, b)
    }

    static func color(fromHex hex: String?) -> Color? {
        guard var value = hex?.trimmingCharacters(in: .whitespacesAndNewlines) else { return nil }
        if value.hasPrefix("#") { value.removeFirst() }
        guard value.count == 6, let rgb = UInt32(value, radix: 16) else { return nil }
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        return Color(nsColor: NSColor(srgbRed: r, green: g, blue: b, alpha: 1))
    }

    var themeFontColor: Color {
        Self.color(fromHex: mermaidTheme.themeVariables["primaryTextColor"]) ?? Color(nsColor: .labelColor)
    }
    var themeElementLineColor: Color {
        Self.color(fromHex: mermaidTheme.themeVariables["primaryBorderColor"]) ?? Color(nsColor: .labelColor)
    }
    var themeConnectorLineColor: Color {
        Self.color(fromHex: mermaidTheme.themeVariables["lineColor"]) ?? Color(nsColor: .secondaryLabelColor)
    }

    var resolvedFontColor: Color { diagramFontColor ?? themeFontColor }
    var resolvedElementLineColor: Color { elementLineColor ?? themeElementLineColor }
    var resolvedConnectorLineColor: Color { connectorLineColor ?? themeConnectorLineColor }

    var diagramFontColorHex: String { diagramFontColor.map(Self.hexString(from:)) ?? "" }
    var elementLineColorHex: String { elementLineColor.map(Self.hexString(from:)) ?? "" }
    var connectorLineColorHex: String { connectorLineColor.map(Self.hexString(from:)) ?? "" }

    var styleSignature: String {
        [
            diagramFontFamily.rawValue,
            String(diagramFontSize),
            String(diagramFontBold),
            String(diagramFontItalic),
            diagramFontColorHex,
            elementLineStyle.rawValue,
            String(elementLineWidth),
            elementLineColorHex,
            connectorLineStyle.rawValue,
            String(connectorLineWidth),
            connectorLineColorHex,
            arrowheadStyle.rawValue
        ].joined(separator: "|")
    }

    var effectiveExportBackgroundHex: String {
        switch previewBackground {
        case .transparent: return "transparent"
        case .white: return "#FFFFFF"
        case .dark: return "#1E1E2E"
        case .custom: return customBackgroundHex
        }
    }

    func showToast(_ message: String) {
        statusToast = message
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            if self.statusToast == message {
                self.statusToast = nil
            }
        }
    }

    func newDocument() {
        if !confirmDiscardIfNeeded() { return }
        fileURL = nil
        savedCode = MermaidLibrary.defaultCode
        code = MermaidLibrary.defaultCode
        isDirty = false
        syntaxError = nil
        syntaxErrorLine = nil
    }

    func applyTemplate(_ template: MermaidTemplate) {
        code = template.code
        showToast("Template \"\(template.name)\" loaded")
    }

    func insertSnippet(_ snippet: MermaidSnippet) {
        pendingSnippet = snippet.code
    }

    func insertElement(_ element: DiagramElement) {
        let trimmedSource = code.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedSource.hasPrefix("flowchart") || trimmedSource.hasPrefix("graph ") else {
            showToast("Load a flowchart to add elements graphically")
            return
        }

        var declaredIDs: [String] = []
        if let regex = try? NSRegularExpression(
            pattern: #"([A-Za-z][A-Za-z0-9_]*)[ \t]*[\[\(\{]"#
        ) {
            let range = NSRange(code.startIndex..., in: code)
            regex.matches(in: code, range: range).forEach { match in
                guard let r = Range(match.range(at: 1), in: code) else { return }
                let id = String(code[r])
                if !declaredIDs.contains(id) { declaredIDs.append(id) }
            }
        }
        var usedIDs = Set(declaredIDs)
        let reserved = Set(["flowchart", "graph", "style", "classDef", "class",
                            "linkStyle", "subgraph", "end", "direction", "click"])

        func freshID() -> String {
            var index = 1
            while true {
                let candidate: String
                if index <= 26 {
                    candidate = String(UnicodeScalar(UInt8(65 + index - 1)))
                } else {
                    candidate = "N\(index)"
                }
                index += 1
                if !usedIDs.contains(candidate) && !reserved.contains(candidate) {
                    usedIDs.insert(candidate)
                    return candidate
                }
            }
        }

        let newID = freshID()
        let fromID = declaredIDs.last ?? freshID()
        let statement = element.template
            .replacingOccurrences(of: "%FROM%", with: fromID)
            .replacingOccurrences(of: "%ID%", with: newID)

        let directives = ["style ", "classDef ", "class ", "linkStyle ", "direction ", "%%"]
        var lines = code.components(separatedBy: .newlines)
        var insertAt = lines.count
        for (index, line) in lines.enumerated() {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if directives.contains(where: { trimmed.hasPrefix($0) }) {
                insertAt = index
                break
            }
        }
        while insertAt > 0 && lines[insertAt - 1].trimmingCharacters(in: .whitespaces).isEmpty {
            insertAt -= 1
        }
        lines.insert("    " + statement, at: insertAt)

        code = lines.joined(separator: "\n")
        showToast("\(element.name) added to the diagram")
    }

    @discardableResult
    func deleteNode(id rawID: String, label: String?) -> Bool {
        let id = rawID.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !id.isEmpty else { return false }

        let escapedID = NSRegularExpression.escapedPattern(for: id)
        let shape = #"(?:\s*(?:\[\[[^\]]*\]\]|\[\([^)]*\)\]|\(\([^)]*\)\)|\{\{[^}]*\}\}|\([^)]*\)|\{[^}]*\}|\[[^\]]*\]))?"#
        let arrow = #"(?:--[^\n>]*?-->|==[^\n=]*?==>|-\.\.->|-\.->|-->|==>|---|===)(?:\|[^|]*\|)?"#
        let token = #"\b\#(escapedID)\b"#
        let targetClause = #"\#(arrow)\s*\#(escapedID)\#(shape)"#
        let sourceClause = #"\#(escapedID)\#(shape)\s*\#(arrow)"#
        let declaration = #"\#(escapedID)\#(shape)"#

        func makeRegex(_ pattern: String) -> NSRegularExpression? {
            try? NSRegularExpression(pattern: pattern, options: [])
        }

        func matches(_ pattern: String, in text: String) -> Bool {
            guard let regex = makeRegex(pattern) else { return false }
            return regex.firstMatch(in: text, options: [],
                                    range: NSRange(text.startIndex..., in: text)) != nil
        }

        func removing(_ pattern: String, from text: String) -> String {
            guard let regex = makeRegex(pattern) else { return text }
            return regex.stringByReplacingMatches(
                in: text,
                options: [],
                range: NSRange(text.startIndex..., in: text),
                withTemplate: ""
            )
        }

        let directDirective = #"^\s*(?:style|class|click)\s+\#(escapedID)\b"#
        let structuralPrefixes = ["classDef ", "direction ", "subgraph ", "end", "linkStyle "]

        var keptLines: [String] = []
        var sourceChanged = false

        for line in code.components(separatedBy: .newlines) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("%%") {
                keptLines.append(line)
                continue
            }
            if structuralPrefixes.contains(where: { trimmed.hasPrefix($0) }) {
                keptLines.append(line)
                continue
            }
            if matches(directDirective, in: line) {
                sourceChanged = true
                continue
            }
            guard matches(token, in: line) else {
                keptLines.append(line)
                continue
            }

            var updated = removing(targetClause, from: line)
            updated = removing(sourceClause, from: updated)
            if matches(token, in: updated) {
                updated = removing(declaration, from: updated)
                updated = removing(token, from: updated)
            }
            if updated != line { sourceChanged = true }

            let indent = String(line.prefix { $0 == " " || $0 == "\t" })
            let content = updated.trimmingCharacters(in: .whitespaces)
            if content.isEmpty { continue }
            keptLines.append(indent + content)
        }

        guard sourceChanged else {
            showToast("Element not found in the source code")
            return false
        }

        code = keptLines.joined(separator: "\n")
        let displayName = label?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        showToast("Deleted \(displayName.isEmpty ? id : displayName)")
        return true
    }

    func openDocument() {
        if !confirmDiscardIfNeeded() { return }
        let panel = NSOpenPanel()
        panel.title = "Open Mermaid Diagram"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.allowsOtherFileTypes = true

        if panel.runModal() == .OK, let url = panel.url {
            load(from: url)
        }
    }

    func load(from url: URL) {
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            fileURL = url
            savedCode = content
            code = content
            isDirty = false
            syntaxError = nil
            syntaxErrorLine = nil
            NSDocumentController.shared.noteNewRecentDocumentURL(url)
            showToast("Opened: \(url.lastPathComponent)")
        } catch {
            presentAlert(title: "Could not open file", message: error.localizedDescription)
        }
    }

    @discardableResult
    func saveDocument() -> Bool {
        if let url = fileURL {
            return write(to: url)
        } else {
            return saveDocumentAs()
        }
    }

    @discardableResult
    func saveDocumentAs() -> Bool {
        let panel = NSSavePanel()
        panel.title = "Save Mermaid Diagram"
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false
        panel.allowsOtherFileTypes = true
        panel.allowedContentTypes = [.plainText]

        let defaultName = fileURL?.lastPathComponent ?? "diagram.mermaid.txt"
        panel.nameFieldStringValue = defaultName.hasSuffix(".mermaid.txt") ? defaultName : "\(defaultName).mermaid.txt"

        guard panel.runModal() == .OK, var url = panel.url else {
            return false
        }

        let fileName = url.lastPathComponent
        if !fileName.lowercased().hasSuffix(".mermaid.txt") {
            let base = url.deletingPathExtension().lastPathComponent
            url = url.deletingLastPathComponent().appendingPathComponent("\(base).mermaid.txt")
        }

        return write(to: url)
    }

    private func write(to url: URL) -> Bool {
        do {
            try code.write(to: url, atomically: true, encoding: .utf8)
            fileURL = url
            savedCode = code
            isDirty = false
            NSDocumentController.shared.noteNewRecentDocumentURL(url)
            showToast("Saved: \(url.lastPathComponent)")
            return true
        } catch {
            presentAlert(title: "Save Failed", message: error.localizedDescription)
            return false
        }
    }

    func confirmDiscardIfNeeded() -> Bool {
        guard isDirty else { return true }
        let alert = NSAlert()
        alert.messageText = "Do you want to save the changes to the current diagram?"
        alert.informativeText = "If you continue without saving, your changes will be lost."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Don't Save")
        alert.addButton(withTitle: "Cancel")

        let response = alert.runModal()
        switch response {
        case .alertFirstButtonReturn:
            return saveDocument()
        case .alertSecondButtonReturn:
            return true
        default:
            return false
        }
    }

    func presentAlert(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .critical
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }
}

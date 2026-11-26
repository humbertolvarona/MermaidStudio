import AppKit
import SwiftUI

struct ExportSheet: View {
    @ObservedObject var document: DiagramDocument
    @ObservedObject var engine: MermaidEngineController
    @Environment(\.dismiss) private var dismiss

    @State private var selectedFormat: ExportFormat = .png
    @State private var selectedDPI: ExportDPI = .dpi300
    @State private var jpegQuality: Double = 0.95
    @State private var forceWhiteBackgroundForRaster: Bool = false
    @State private var isExporting: Bool = false
    @State private var exportError: String? = nil

    private var effectiveBackgroundHex: String {
        if selectedFormat == .jpeg || forceWhiteBackgroundForRaster {
            return document.effectiveExportBackgroundHex == "transparent" ? "#FFFFFF" : document.effectiveExportBackgroundHex
        }
        return document.effectiveExportBackgroundHex
    }

    private var estimatedPixels: (Int, Int) {
        let scale = Double(selectedDPI.rawValue) / 96.0
        let w = (document.svgSize.width + document.exportPadding * 2) * scale
        let h = (document.svgSize.height + document.exportPadding * 2) * scale
        return (max(1, Int(round(w))), max(1, Int(round(h))))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Image(systemName: "square.and.arrow.up.on.square")
                    .font(.title2)
                    .foregroundColor(.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Export Figure")
                        .font(.headline)
                    Text("Generate high-resolution images ready for publication.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("File Format")
                    .font(.subheadline.weight(.medium))
                Picker("Format", selection: $selectedFormat) {
                    ForEach(ExportFormat.allCases) { fmt in
                        Text(fmt.rawValue).tag(fmt)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }

            if selectedFormat.supportsDPI {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Resolution (DPI)")
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text(selectedDPI.subtitle)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    Picker("DPI", selection: $selectedDPI) {
                        ForEach(ExportDPI.allCases) { dpi in
                            Text("\(dpi.rawValue) DPI").tag(dpi)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
            }

            if selectedFormat == .jpeg {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("JPEG Quality")
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text("\(Int(round(jpegQuality * 100)))%")
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.secondary)
                    }
                    Slider(value: $jpegQuality, in: 0.5...1.0, step: 0.05)
                }
            }

            if selectedFormat.supportsTransparency && selectedFormat != .svg {
                Toggle("Use solid white background (no transparency)", isOn: $forceWhiteBackgroundForRaster)
                    .font(.caption)
            } else if selectedFormat == .jpeg && document.effectiveExportBackgroundHex == "transparent" {
                Label("JPEG does not support transparency; a white background will be used.", systemImage: "info.circle")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Estimated Dimensions")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    if selectedFormat == .svg {
                        let w = Int(document.svgSize.width + document.exportPadding * 2)
                        let h = Int(document.svgSize.height + document.exportPadding * 2)
                        Text("\(w) × \(h) pt (Vector)")
                            .font(.callout.monospacedDigit().weight(.medium))
                    } else {
                        Text("\(estimatedPixels.0) × \(estimatedPixels.1) px  •  \(selectedDPI.rawValue) DPI")
                            .font(.callout.monospacedDigit().weight(.medium))
                    }
                }
                Spacer()
            }
            .padding(10)
            .background(Color.secondary.opacity(0.08))
            .cornerRadius(8)

            if let err = exportError {
                Text(err)
                    .font(.caption)
                    .foregroundColor(.red)
            }

            Divider()

            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)

                Spacer()

                if selectedFormat != .svg {
                    Button {
                        Task { await copyToClipboard() }
                    } label: {
                        Label("Copy to Clipboard", systemImage: "doc.on.clipboard")
                    }
                    .disabled(isExporting || document.svgSize.width <= 0)
                }

                Button {
                    Task { await saveToFile() }
                } label: {
                    if isExporting {
                        ProgressView()
                            .controlSize(.small)
                            .padding(.horizontal, 8)
                    } else {
                        Label("Save \(selectedFormat.rawValue)…", systemImage: "square.and.arrow.down")
                    }
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
                .disabled(isExporting || document.svgSize.width <= 0)
            }
        }
        .padding(22)
        .frame(width: 470)
    }

    private func saveToFile() async {
        isExporting = true
        exportError = nil
        defer { isExporting = false }

        do {
            let outputData: Data
            if selectedFormat == .svg {
                let svgData = try await engine.exportSVGData(padding: document.exportPadding)
                guard let svgText = String(data: svgData, encoding: .utf8), !svgText.isEmpty else {
                    throw ExportError.encodingFailed("Empty SVG.")
                }
                outputData = svgData
            } else {
                let rawPNG = try await engine.rasterizeDiagram(
                    dpi: selectedDPI,
                    backgroundHex: effectiveBackgroundHex,
                    padding: document.exportPadding
                )
                outputData = try ImageExporter.encode(
                    pngData: rawPNG,
                    format: selectedFormat,
                    dpi: selectedDPI,
                    jpegQuality: jpegQuality
                )
            }

            let panel = NSSavePanel()
            panel.title = "Export Figure as \(selectedFormat.rawValue)"
            panel.allowedContentTypes = [selectedFormat.utType]
            panel.canCreateDirectories = true

            let baseName = document.fileURL?
                .lastPathComponent
                .replacingOccurrences(of: ".mermaid.txt", with: "")
                .replacingOccurrences(of: ".mmd", with: "")
                ?? "diagram"
            let dpiSuffix = selectedFormat.supportsDPI ? "_\(selectedDPI.rawValue)dpi" : ""
            panel.nameFieldStringValue = "\(baseName)\(dpiSuffix).\(selectedFormat.fileExtension)"

            if panel.runModal() == .OK, let url = panel.url {
                try outputData.write(to: url, options: .atomic)
                document.showToast("Exported: \(url.lastPathComponent)")
                dismiss()
            }
        } catch {
            exportError = error.localizedDescription
        }
    }

    private func copyToClipboard() async {
        isExporting = true
        exportError = nil
        defer { isExporting = false }

        do {
            let rawPNG = try await engine.rasterizeDiagram(
                dpi: selectedDPI,
                backgroundHex: effectiveBackgroundHex,
                padding: document.exportPadding
            )
            try ImageExporter.copyImageToClipboard(pngData: rawPNG, dpi: selectedDPI)
            document.showToast("Figure copied to clipboard (\(selectedDPI.rawValue) DPI)")
            dismiss()
        } catch {
            exportError = error.localizedDescription
        }
    }
}

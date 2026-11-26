import SwiftUI

struct InspectorView: View {
    @ObservedObject var document: DiagramDocument
    @ObservedObject var engine: MermaidEngineController

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                inspectorSection("Diagram Style", icon: "paintbrush") {
                    VStack(alignment: .leading, spacing: 10) {
                        labeledControl("Theme") {
                            Picker("Theme", selection: $document.mermaidTheme) {
                                ForEach(MermaidTheme.allCases) { theme in
                                    Text(theme.displayName).tag(theme)
                                }
                            }
                            .labelsHidden()
                        }

                        labeledControl("Stroke") {
                            Picker("Stroke", selection: $document.mermaidLook) {
                                ForEach(MermaidLook.allCases) { look in
                                    Text(look.displayName).tag(look)
                                }
                            }
                            .labelsHidden()
                        }

                        labeledControl("Curve (Flowchart)") {
                            Picker("Curve", selection: $document.flowchartCurve) {
                                ForEach(FlowchartCurve.allCases) { curve in
                                    Text(curve.displayName).tag(curve)
                                }
                            }
                            .labelsHidden()
                        }
                    }
                }

                Divider()

                inspectorSection("Diagram Typography", icon: "textformat") {
                    VStack(alignment: .leading, spacing: 10) {
                        labeledControl("Font Family") {
                            Picker("Font Family", selection: $document.diagramFontFamily) {
                                ForEach(DiagramFontFamily.allCases) { font in
                                    Text(font.displayName).tag(font)
                                }
                            }
                            .labelsHidden()
                        }

                        HStack {
                            Text("Font Size")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Stepper("\(Int(document.diagramFontSize)) pt", value: $document.diagramFontSize, in: 8...36, step: 1)
                                .font(.system(size: 12).monospacedDigit())
                        }

                        HStack(spacing: 16) {
                            Toggle("Bold", isOn: $document.diagramFontBold)
                                .font(.system(size: 12))
                            Toggle("Italic", isOn: $document.diagramFontItalic)
                                .font(.system(size: 12))
                        }

                        colorRow("Text Color", color: fontColorBinding, reset: document.diagramFontColor == nil ? nil : {
                            document.diagramFontColor = nil
                        })
                    }
                }

                Divider()

                inspectorSection("Lines & Arrows", icon: "line.horizontal.3") {
                    VStack(alignment: .leading, spacing: 10) {
                        labeledControl("Element Style") {
                            Picker("Element Style", selection: $document.elementLineStyle) {
                                ForEach(DiagramLineStyle.allCases) { style in
                                    Text(style.displayName).tag(style)
                                }
                            }
                            .labelsHidden()
                        }

                        HStack {
                            Text("Element Thickness")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Stepper(String(format: "%.1f pt", document.elementLineWidth), value: $document.elementLineWidth, in: 0.5...8, step: 0.5)
                                .font(.system(size: 12).monospacedDigit())
                        }

                        colorRow("Element Color", color: elementColorBinding, reset: document.elementLineColor == nil ? nil : {
                            document.elementLineColor = nil
                        })

                        Divider()

                        labeledControl("Line Style") {
                            Picker("Line Style", selection: $document.connectorLineStyle) {
                                ForEach(DiagramLineStyle.allCases) { style in
                                    Text(style.displayName).tag(style)
                                }
                            }
                            .labelsHidden()
                        }

                        labeledControl("Arrowhead") {
                            Picker("Arrowhead", selection: $document.arrowheadStyle) {
                                ForEach(ArrowheadStyle.allCases) { style in
                                    Text(style.displayName).tag(style)
                                }
                            }
                            .labelsHidden()
                        }

                        HStack {
                            Text("Arrow Thickness")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Stepper(String(format: "%.1f pt", document.connectorLineWidth), value: $document.connectorLineWidth, in: 0.5...8, step: 0.5)
                                .font(.system(size: 12).monospacedDigit())
                        }

                        colorRow("Arrow Color", color: connectorColorBinding, reset: document.connectorLineColor == nil ? nil : {
                            document.connectorLineColor = nil
                        })
                    }
                }

                Divider()

                inspectorSection("Background & Export", icon: "square.on.square") {
                    VStack(alignment: .leading, spacing: 10) {
                        labeledControl("Background") {
                            Picker("Background", selection: $document.previewBackground) {
                                ForEach(PreviewBackgroundMode.allCases) { mode in
                                    Text(mode.displayName).tag(mode)
                                }
                            }
                            .labelsHidden()
                        }

                        if document.previewBackground == .custom {
                            HStack {
                                Text("Color")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                Spacer()
                                ColorPicker("", selection: $document.customBackgroundColor, supportsOpacity: false)
                                    .labelsHidden()
                            }
                        }

                        if document.previewBackground == .transparent {
                            Toggle("Show Grid", isOn: $document.showTransparencyGrid)
                                .font(.system(size: 12))
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Figure Margin")
                                    .font(.system(size: 12))
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text("\(Int(document.exportPadding)) px")
                                    .font(.system(size: 12).monospacedDigit())
                                    .foregroundColor(.secondary)
                            }
                            Slider(value: $document.exportPadding, in: 0...80, step: 4)
                        }
                    }
                }

                Divider()

                inspectorSection("Code Editor", icon: "chevron.left.forwardslash.chevron.right") {
                    VStack(alignment: .leading, spacing: 10) {
                        labeledControl("Appearance") {
                            Picker("Appearance", selection: $document.editorColorScheme) {
                                ForEach(EditorColorScheme.allCases) { scheme in
                                    Text(scheme.displayName).tag(scheme)
                                }
                            }
                            .labelsHidden()
                        }

                        HStack {
                            Text("Font")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Stepper("\(Int(document.editorFontSize)) pt", value: $document.editorFontSize, in: 10...24, step: 1)
                                .font(.system(size: 12).monospacedDigit())
                        }

                        Toggle("Live Rendering", isOn: $document.liveRenderEnabled)
                            .font(.system(size: 12))
                    }
                }

                Divider()

                inspectorSection("Add Element", icon: "square.grid.2x2") {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 96), spacing: 6)],
                        spacing: 6
                    ) {
                        ForEach(MermaidLibrary.elements) { element in
                            Button {
                                document.insertElement(element)
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: element.icon)
                                        .font(.system(size: 12))
                                        .foregroundColor(.accentColor)
                                        .frame(width: 14)
                                    Text(element.name)
                                        .font(.system(size: 12))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.75)
                                }
                                .padding(.horizontal, 6)
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.secondary.opacity(0.08))
                                .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                            .help("Insert \(element.name) into the diagram")
                        }
                    }
                }

                Divider()

                inspectorSection("Insert Snippet", icon: "plus.square.on.square") {
                    VStack(spacing: 6) {
                        ForEach(MermaidLibrary.snippets) { snippet in
                            Button {
                                document.insertSnippet(snippet)
                            } label: {
                                HStack {
                                    Text(snippet.title)
                                        .font(.system(size: 12))
                                    Spacer()
                                    Image(systemName: "plus.circle")
                                        .font(.system(size: 12))
                                        .foregroundColor(.accentColor)
                                }
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(Color.secondary.opacity(0.08))
                                .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .font(.system(size: 12))
            .padding(14)
        }
        .frame(minWidth: 230, idealWidth: 255, maxWidth: 300)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private func inspectorSection<Content: View>(
        _ title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)
            content()
        }
    }

    private func labeledControl<Content: View>(
        _ label: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            content()
                .font(.system(size: 12))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func colorRow(_ label: String, color: Binding<Color>, reset: (() -> Void)?) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            Spacer()
            if let reset = reset {
                Button(action: reset) {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
                .help("Use theme color")
            }
            ColorPicker("", selection: color, supportsOpacity: false)
                .font(.system(size: 12))
                .labelsHidden()
                .frame(width: 44)
        }
    }

    private var fontColorBinding: Binding<Color> {
        Binding(get: { document.resolvedFontColor }, set: { document.diagramFontColor = $0 })
    }
    private var elementColorBinding: Binding<Color> {
        Binding(get: { document.resolvedElementLineColor }, set: { document.elementLineColor = $0 })
    }
    private var connectorColorBinding: Binding<Color> {
        Binding(get: { document.resolvedConnectorLineColor }, set: { document.connectorLineColor = $0 })
    }
}

import AppKit
import SwiftUI

final class MermaidCodeTextView: NSTextView {
    override func changeColor(_ sender: Any?) {
        if sender is NSColorPanel { return }
        super.changeColor(sender)
    }
}

struct PlainCodeEditorView: NSViewRepresentable {
    @Binding var text: String
    @Binding var pendingSnippet: String?
    var fontSize: Double
    var colorScheme: EditorColorScheme

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.borderType = .noBorder

        let textView = MermaidCodeTextView()
        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.allowsUndo = true
        textView.usesFindBar = true
        textView.isIncrementalSearchingEnabled = true
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.isHorizontallyResizable = true
        textView.isVerticallyResizable = true
        textView.autoresizingMask = [.width]
        textView.textContainerInset = NSSize(width: 10, height: 12)
        textView.textContainer?.widthTracksTextView = false
        textView.textContainer?.containerSize = NSSize(width: 100000, height: 100000)
        textView.maxSize = NSSize(width: 100000, height: 100000)

        scrollView.documentView = textView

        context.coordinator.textView = textView
        context.coordinator.scrollView = scrollView

        textView.string = text
        context.coordinator.applyAppearance(colorScheme, fontSize: fontSize)

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = context.coordinator.textView else { return }

        if textView.string != text && !context.coordinator.isUpdatingFromEditor {
            let selected = textView.selectedRange()
            textView.string = text
            let safeLoc = min(selected.location, (text as NSString).length)
            textView.setSelectedRange(NSRange(location: safeLoc, length: 0))
        }

        if let snippet = pendingSnippet {
            if !context.coordinator.isInsertingSnippet {
                context.coordinator.isInsertingSnippet = true
                DispatchQueue.main.async {
                    textView.insertText(snippet, replacementRange: textView.selectedRange())
                    self.pendingSnippet = nil
                    context.coordinator.isInsertingSnippet = false
                }
            }
        } else {
            context.coordinator.isInsertingSnippet = false
        }

        if context.coordinator.lastFontSize != fontSize || context.coordinator.lastColorScheme != colorScheme {
            context.coordinator.applyAppearance(colorScheme, fontSize: fontSize)
        }
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: PlainCodeEditorView
        weak var textView: NSTextView?
        weak var scrollView: NSScrollView?
        var isUpdatingFromEditor = false
        var isInsertingSnippet = false
        var lastFontSize: Double = 0
        var lastColorScheme: EditorColorScheme = .system

        init(_ parent: PlainCodeEditorView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = textView else { return }
            isUpdatingFromEditor = true
            parent.text = textView.string
            isUpdatingFromEditor = false
        }

        func applyAppearance(_ scheme: EditorColorScheme, fontSize: Double) {
            guard let textView = textView, let scrollView = scrollView else { return }

            switch scheme {
            case .system:
                scrollView.appearance = nil
            case .light:
                scrollView.appearance = NSAppearance(named: .aqua)
            case .dark:
                scrollView.appearance = NSAppearance(named: .darkAqua)
            }

            let background = NSColor(srgbRed: 0.95, green: 0.95, blue: 0.95, alpha: 1.0)
            let foreground = NSColor(srgbRed: 0.00, green: 0.00, blue: 0.00, alpha: 1.0)
            textView.drawsBackground = true
            textView.backgroundColor = background
            textView.textColor = foreground
            textView.insertionPointColor = foreground
            scrollView.drawsBackground = true
            scrollView.backgroundColor = background

            let font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .regular)
            textView.font = font
            textView.typingAttributes = [
                .font: font,
                .foregroundColor: foreground
            ]

            lastFontSize = fontSize
            lastColorScheme = scheme
        }
    }
}

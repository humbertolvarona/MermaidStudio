import AppKit
import Foundation
import ImageIO
import UniformTypeIdentifiers

enum ExportFormat: String, CaseIterable, Identifiable {
    case png = "PNG"
    case tiff = "TIFF"
    case jpeg = "JPEG"
    case svg = "SVG"

    var id: String { rawValue }

    var fileExtension: String {
        switch self {
        case .png: return "png"
        case .tiff: return "tiff"
        case .jpeg: return "jpg"
        case .svg: return "svg"
        }
    }

    var utType: UTType {
        switch self {
        case .png: return .png
        case .tiff: return .tiff
        case .jpeg: return .jpeg
        case .svg: return .svg
        }
    }

    var supportsTransparency: Bool {
        switch self {
        case .png, .tiff, .svg: return true
        case .jpeg: return false
        }
    }

    var supportsDPI: Bool {
        self != .svg
    }
}

enum ExportDPI: Int, CaseIterable, Identifiable {
    case dpi300 = 300
    case dpi400 = 400
    case dpi500 = 500
    case dpi600 = 600
    case dpi750 = 750

    var id: Int { rawValue }

    var label: String {
        "\(rawValue) DPI"
    }

    var subtitle: String {
        switch self {
        case .dpi300: return "Print Standard"
        case .dpi400: return "High Quality"
        case .dpi500: return "Publishing"
        case .dpi600: return "Scientific Publication"
        case .dpi750: return "Ultra High Resolution"
        }
    }
}

enum ExportError: LocalizedError {
    case invalidImageData
    case encodingFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidImageData:
            return "Generated image data could not be decoded."
        case .encodingFailed(let reason):
            return "Image encoding failed: \(reason)"
        }
    }
}

enum ImageExporter {
    static func encode(
        pngData: Data,
        format: ExportFormat,
        dpi: ExportDPI,
        jpegQuality: Double = 0.95
    ) throws -> Data {
        guard let source = CGImageSourceCreateWithData(pngData as CFData, nil),
              let cgImage = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            throw ExportError.invalidImageData
        }

        let targetUTType: CFString
        switch format {
        case .png:
            targetUTType = UTType.png.identifier as CFString
        case .tiff:
            targetUTType = UTType.tiff.identifier as CFString
        case .jpeg:
            targetUTType = UTType.jpeg.identifier as CFString
        case .svg:
            throw ExportError.encodingFailed("Use SVG string export directly.")
        }

        let outputData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(outputData, targetUTType, 1, nil) else {
            throw ExportError.encodingFailed("Could not create the image destination.")
        }

        let dpiValue = Double(dpi.rawValue)
        var properties: [CFString: Any] = [
            kCGImagePropertyDPIWidth: dpiValue,
            kCGImagePropertyDPIHeight: dpiValue
        ]

        switch format {
        case .png:
            let pixelsPerMeter = Int(round(dpiValue / 0.0254))
            properties[kCGImagePropertyPNGDictionary] = [
                kCGImagePropertyPNGXPixelsPerMeter: pixelsPerMeter,
                kCGImagePropertyPNGYPixelsPerMeter: pixelsPerMeter
            ]
        case .tiff:
            properties[kCGImagePropertyTIFFDictionary] = [
                kCGImagePropertyTIFFXResolution: dpiValue,
                kCGImagePropertyTIFFYResolution: dpiValue,
                kCGImagePropertyTIFFResolutionUnit: 2,
                kCGImagePropertyTIFFCompression: 5
            ]
        case .jpeg:
            properties[kCGImageDestinationLossyCompressionQuality] = max(0.1, min(1.0, jpegQuality))
            properties[kCGImagePropertyJFIFDictionary] = [
                kCGImagePropertyJFIFXDensity: Int(dpiValue),
                kCGImagePropertyJFIFYDensity: Int(dpiValue),
                kCGImagePropertyJFIFDensityUnit: 1
            ]
        case .svg:
            break
        }

        CGImageDestinationAddImage(destination, cgImage, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else {
            throw ExportError.encodingFailed("Failed to write the \(format.rawValue) file.")
        }

        return outputData as Data
    }

    static func copyImageToClipboard(pngData: Data, dpi: ExportDPI) throws {
        let encodedPNG = try encode(pngData: pngData, format: .png, dpi: dpi)
        let encodedTIFF = try encode(pngData: pngData, format: .tiff, dpi: dpi)

        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.declareTypes([.png, .tiff], owner: nil)
        pasteboard.setData(encodedPNG, forType: .png)
        pasteboard.setData(encodedTIFF, forType: .tiff)
    }
}

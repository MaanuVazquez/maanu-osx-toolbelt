import AppKit
import Foundation

public enum HelmetIcon {
    /// Draws a minimalistic worker helmet centered inside `rect`.
    /// When `isTemplate` is true, draws a monochrome silhouette suitable for macOS menu bar templates.
    public static func drawHelmet(in rect: CGRect, isTemplate: Bool) {
        guard let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.saveGState()

        let w = rect.width
        let h = rect.height
        let ox = rect.origin.x
        let oy = rect.origin.y

        // Coordinates are in AppKit bottom-left origin space.
        let brimY = oy + h * 0.27
        let brimHeight = h * 0.115
        let brimLeft = ox + w * 0.08
        let brimRight = ox + w * 0.92
        let brimRect = CGRect(x: brimLeft, y: brimY, width: brimRight - brimLeft, height: brimHeight)

        let domeLeft = ox + w * 0.165
        let domeRight = ox + w * 0.835
        let domeBaseY = brimY + brimHeight * 0.72
        let domeTopY = oy + h * 0.77
        let domeWidth = domeRight - domeLeft
        let domeMidX = ox + w * 0.50

        let domePath = CGMutablePath()
        domePath.move(to: CGPoint(x: domeLeft, y: domeBaseY))
        domePath.addCurve(
            to: CGPoint(x: domeMidX, y: domeTopY),
            control1: CGPoint(x: domeLeft, y: domeBaseY + (domeTopY - domeBaseY) * 0.74),
            control2: CGPoint(x: domeMidX - domeWidth * 0.27, y: domeTopY)
        )
        domePath.addCurve(
            to: CGPoint(x: domeRight, y: domeBaseY),
            control1: CGPoint(x: domeMidX + domeWidth * 0.27, y: domeTopY),
            control2: CGPoint(x: domeRight, y: domeBaseY + (domeTopY - domeBaseY) * 0.74)
        )
        domePath.closeSubpath()

        // Center structural ridge on top of the helmet dome.
        let ridgeWidth = w * 0.145
        let ridgeBottomY = domeBaseY + (domeTopY - domeBaseY) * 0.34
        let ridgeTopY = oy + h * 0.825
        let ridgeRect = CGRect(
            x: domeMidX - ridgeWidth / 2,
            y: ridgeBottomY,
            width: ridgeWidth,
            height: ridgeTopY - ridgeBottomY
        )
        let ridgePath = CGPath(
            roundedRect: ridgeRect,
            cornerWidth: ridgeWidth * 0.45,
            cornerHeight: ridgeWidth * 0.45,
            transform: nil
        )

        let brimPath = CGPath(
            roundedRect: brimRect,
            cornerWidth: brimHeight * 0.48,
            cornerHeight: brimHeight * 0.48,
            transform: nil
        )

        if isTemplate {
            ctx.setFillColor(NSColor.black.cgColor)
            ctx.addPath(domePath)
            ctx.fillPath()

            ctx.addPath(ridgePath)
            ctx.fillPath()

            ctx.addPath(brimPath)
            ctx.fillPath()

            // Crisp negative-space separation lines so the ridge reads cleanly at 18pt.
            let cutoutStroke = max(1.0, w * 0.042)
            ctx.setBlendMode(.clear)
            ctx.setLineWidth(cutoutStroke)
            ctx.setLineCap(.round)
            let lineBottom = domeBaseY + (domeTopY - domeBaseY) * 0.28
            let lineTop = domeTopY - (domeTopY - domeBaseY) * 0.14
            let offsetX = ridgeWidth * 0.62

            ctx.move(to: CGPoint(x: domeMidX - offsetX, y: lineBottom))
            ctx.addLine(to: CGPoint(x: domeMidX - offsetX * 0.86, y: lineTop))
            ctx.move(to: CGPoint(x: domeMidX + offsetX, y: lineBottom))
            ctx.addLine(to: CGPoint(x: domeMidX + offsetX * 0.86, y: lineTop))
            ctx.strokePath()
        } else {
            let colorSpace = CGColorSpaceCreateDeviceRGB()

            // Soft contact shadow below brim.
            ctx.saveGState()
            ctx.setShadow(
                offset: CGSize(width: 0, height: -h * 0.025),
                blur: h * 0.055,
                color: NSColor(calibratedWhite: 0.0, alpha: 0.32).cgColor
            )
            ctx.setFillColor(NSColor(calibratedRed: 0.90, green: 0.58, blue: 0.05, alpha: 1.0).cgColor)
            ctx.addPath(brimPath)
            ctx.fillPath()
            ctx.restoreGState()

            // Dome gradient (safety amber).
            ctx.saveGState()
            ctx.addPath(domePath)
            ctx.clip()
            let domeColors = [
                NSColor(calibratedRed: 1.00, green: 0.78, blue: 0.22, alpha: 1.0).cgColor,
                NSColor(calibratedRed: 0.93, green: 0.60, blue: 0.05, alpha: 1.0).cgColor,
            ] as CFArray
            if let gradient = CGGradient(colorsSpace: colorSpace, colors: domeColors, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: domeMidX, y: domeTopY),
                    end: CGPoint(x: domeMidX, y: domeBaseY),
                    options: []
                )
            }
            ctx.restoreGState()

            // Center ridge slightly lighter to catch top light.
            ctx.saveGState()
            ctx.addPath(ridgePath)
            ctx.clip()
            let ridgeColors = [
                NSColor(calibratedRed: 1.00, green: 0.86, blue: 0.38, alpha: 1.0).cgColor,
                NSColor(calibratedRed: 0.96, green: 0.68, blue: 0.12, alpha: 1.0).cgColor,
            ] as CFArray
            if let gradient = CGGradient(colorsSpace: colorSpace, colors: ridgeColors, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: domeMidX, y: ridgeTopY),
                    end: CGPoint(x: domeMidX, y: ridgeBottomY),
                    options: []
                )
            }
            ctx.restoreGState()

            // Subtle dark bevel lines flanking the ridge.
            ctx.saveGState()
            ctx.setStrokeColor(NSColor(calibratedRed: 0.65, green: 0.39, blue: 0.02, alpha: 0.35).cgColor)
            ctx.setLineWidth(max(1.0, w * 0.012))
            ctx.addPath(ridgePath)
            ctx.strokePath()
            ctx.restoreGState()

            // Brim with clean top highlight.
            ctx.saveGState()
            ctx.addPath(brimPath)
            ctx.clip()
            let brimColors = [
                NSColor(calibratedRed: 0.98, green: 0.72, blue: 0.14, alpha: 1.0).cgColor,
                NSColor(calibratedRed: 0.86, green: 0.53, blue: 0.04, alpha: 1.0).cgColor,
            ] as CFArray
            if let gradient = CGGradient(colorsSpace: colorSpace, colors: brimColors, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: domeMidX, y: brimY + brimHeight),
                    end: CGPoint(x: domeMidX, y: brimY),
                    options: []
                )
            }
            ctx.restoreGState()
        }

        ctx.restoreGState()
    }

    /// Returns a crisp monochrome template NSImage for the macOS menu bar.
    public static func menuBarImage(size: CGFloat = 18) -> NSImage {
        let image = NSImage(size: NSSize(width: size, height: size), flipped: false) { rect in
            let inset = size * 0.04
            drawHelmet(in: rect.insetBy(dx: inset, dy: inset), isTemplate: true)
            return true
        }
        image.isTemplate = true
        return image
    }

    /// Returns a full-color macOS app icon image at the requested pixel dimension.
    public static func appIconImage(pixelSize: Int = 512) -> NSImage {
        let side = CGFloat(pixelSize)
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            let colorSpace = CGColorSpaceCreateDeviceRGB()

            // Standard macOS icon safe inset (~10% padding around squircle tile).
            let tileInset = side * 0.095
            let tileRect = rect.insetBy(dx: tileInset, dy: tileInset)
            let cornerRadius = tileRect.width * 0.225
            let tilePath = CGPath(
                roundedRect: tileRect,
                cornerWidth: cornerRadius,
                cornerHeight: cornerRadius,
                transform: nil
            )

            // Subtle drop shadow for macOS icon tile.
            ctx.saveGState()
            ctx.setShadow(
                offset: CGSize(width: 0, height: -side * 0.015),
                blur: side * 0.03,
                color: NSColor(calibratedWhite: 0.0, alpha: 0.28).cgColor
            )
            ctx.setFillColor(NSColor(calibratedRed: 0.14, green: 0.15, blue: 0.17, alpha: 1.0).cgColor)
            ctx.addPath(tilePath)
            ctx.fillPath()
            ctx.restoreGState()

            // Deep graphite background gradient.
            ctx.saveGState()
            ctx.addPath(tilePath)
            ctx.clip()
            let bgColors = [
                NSColor(calibratedRed: 0.20, green: 0.21, blue: 0.24, alpha: 1.0).cgColor,
                NSColor(calibratedRed: 0.11, green: 0.12, blue: 0.14, alpha: 1.0).cgColor,
            ] as CFArray
            if let gradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0]) {
                ctx.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: tileRect.midX, y: tileRect.maxY),
                    end: CGPoint(x: tileRect.midX, y: tileRect.minY),
                    options: []
                )
            }

            // Hairline inner rim highlight.
            ctx.setStrokeColor(NSColor(calibratedWhite: 1.0, alpha: 0.12).cgColor)
            ctx.setLineWidth(max(1.0, side * 0.004))
            ctx.addPath(tilePath)
            ctx.strokePath()
            ctx.restoreGState()

            // Centered minimalistic worker helmet.
            let helmetInset = tileRect.width * 0.16
            let helmetRect = tileRect.insetBy(dx: helmetInset, dy: helmetInset)
            drawHelmet(in: helmetRect, isTemplate: false)
            return true
        }
        image.isTemplate = false
        return image
    }

    /// Renders PNG data for the macOS app icon at exact pixel dimensions.
    public static func appIconPNGData(pixelSize: Int) -> Data? {
        guard let rep = NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: pixelSize,
            pixelsHigh: pixelSize,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ) else {
            return nil
        }

        rep.size = NSSize(width: pixelSize, height: pixelSize)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        let image = appIconImage(pixelSize: pixelSize)
        image.draw(in: NSRect(x: 0, y: 0, width: pixelSize, height: pixelSize))
        NSGraphicsContext.restoreGraphicsState()

        return rep.representation(using: .png, properties: [:])
    }
}

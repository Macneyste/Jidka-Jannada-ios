import SwiftUI
import UIKit

/// Draws a view into an image at 1 pixel per point, so tests can check that artwork is really on screen.
@MainActor
enum ViewSnapshot {
    static func image(_ view: some View, width: CGFloat, height: CGFloat? = nil, dark: Bool = false) -> UIImage? {
        let renderer = ImageRenderer(
            content: view.frame(width: width, height: height).environment(\.colorScheme, dark ? .dark : .light)
        )
        renderer.scale = 1
        return renderer.uiImage
    }

    /// The colour of one pixel, counted from the top left corner.
    static func color(in image: UIImage, x: CGFloat, y: CGFloat) -> (red: Int, green: Int, blue: Int)? {
        guard let source = image.cgImage else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        let drawn = pixel.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            // Core Graphics counts from the bottom.
            let origin = CGPoint(x: -x, y: y - CGFloat(source.height) + 1)
            context.draw(source, in: CGRect(origin: origin, size: CGSize(width: source.width, height: source.height)))
            return true
        }
        return drawn ? (Int(pixel[0]), Int(pixel[1]), Int(pixel[2])) : nil
    }

    /// The share of pixels in a region that pass the check, looked at every second point.
    static func share(in image: UIImage, region: CGRect, where matches: ((red: Int, green: Int, blue: Int)) -> Bool) -> Double {
        var total = 0, found = 0
        for y in stride(from: region.minY, to: region.maxY, by: 2) {
            for x in stride(from: region.minX, to: region.maxX, by: 2) {
                guard let color = color(in: image, x: x, y: y) else { continue }
                total += 1
                if matches(color) { found += 1 }
            }
        }
        return total == 0 ? 0 : Double(found) / Double(total)
    }
}

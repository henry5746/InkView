import SwiftUI

// MARK: - Color from hex string
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: UInt64
        switch hex.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (1, 1, 1)
        }
        self.init(
            red:   Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255
        )
    }
}

// MARK: - Remove white background (for AI-generated tattoos)
extension UIImage {
    /// Converts near-white pixels to transparent so the tattoo overlays on the camera cleanly.
    func removingWhiteBackground(threshold: CGFloat = 0.88) -> UIImage {
        guard let cgImg = cgImage else { return self }
        let w = cgImg.width, h = cgImg.height
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * w
        var raw = [UInt8](repeating: 0, count: h * bytesPerRow)

        guard let ctx = CGContext(
            data: &raw, width: w, height: h,
            bitsPerComponent: 8, bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return self }

        ctx.draw(cgImg, in: CGRect(x: 0, y: 0, width: w, height: h))

        for i in 0..<(w * h) {
            let base = i * 4
            let r = CGFloat(raw[base])   / 255
            let g = CGFloat(raw[base+1]) / 255
            let b = CGFloat(raw[base+2]) / 255
            // Smooth alpha falloff: fully transparent when all channels > threshold
            let brightness = (r + g + b) / 3
            if brightness > threshold {
                let alpha = (1 - brightness) / (1 - threshold)
                raw[base+3] = UInt8(max(0, min(1, alpha)) * 255)
            }
        }

        guard let newCG = ctx.makeImage() else { return self }
        return UIImage(cgImage: newCG, scale: scale, orientation: imageOrientation)
    }
}

// MARK: - UIImage compositing
extension UIImage {
    /// Composite a tattoo design on top of a base photo, respecting position, size, and rotation.
    func compositingTattoo(
        design: UIImage,
        position: CGPoint,
        size: CGFloat,
        rotation: Angle,
        screenSize: CGSize
    ) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: self.size)
        return renderer.image { ctx in
            self.draw(in: CGRect(origin: .zero, size: self.size))

            let scaleX = self.size.width  / screenSize.width
            let scaleY = self.size.height / screenSize.height

            let photoSize = CGSize(
                width:  size * scaleX,
                height: size * scaleY
            )
            let photoPos = CGPoint(
                x: position.x * scaleX,
                y: position.y * scaleY
            )

            ctx.cgContext.saveGState()
            ctx.cgContext.translateBy(x: photoPos.x, y: photoPos.y)
            ctx.cgContext.rotate(by: CGFloat(rotation.radians))
            design.draw(in: CGRect(
                x: -photoSize.width / 2,
                y: -photoSize.height / 2,
                width:  photoSize.width,
                height: photoSize.height
            ))
            ctx.cgContext.restoreGState()
        }
    }
}

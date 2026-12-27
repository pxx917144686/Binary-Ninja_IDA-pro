import AppKit

extension NSImage {
    /// 将图像渲染为 macOS 风格的应用图标。
    /// 系统图标的形状只占画布约 80%，四周保留透明安全边距，
    /// 这样放进 Dock / Finder / 关于页时不会比其它图标显得大。
    func asMacOSAppIcon() -> NSImage? {
        let size = self.size
        let scale: CGFloat = 2.0
        let pixelSize = NSSize(width: size.width * scale, height: size.height * scale)

        guard let cgImage = self.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return nil
        }

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue

        guard let context = CGContext(
            data: nil,
            width: Int(pixelSize.width),
            height: Int(pixelSize.height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: bitmapInfo
        ) else {
            return nil
        }

        let canvas = CGRect(origin: .zero, size: pixelSize)
        let inset = pixelSize.width * 0.10
        let rect = canvas.insetBy(dx: inset, dy: inset)
        let cornerRadius = rect.width * 0.22

        let shape = CGPath(
            roundedRect: rect,
            cornerWidth: cornerRadius,
            cornerHeight: cornerRadius,
            transform: nil
        )

        // 轻微投影
        context.saveGState()
        context.setShadow(
            offset: CGSize(width: 0, height: -2 * scale),
            blur: 10 * scale,
            color: NSColor.black.withAlphaComponent(0.22).cgColor
        )
        context.addPath(shape)
        context.setFillColor(NSColor.black.cgColor)
        context.fillPath()
        context.restoreGState()

        // 白色圆角底 + 角色图
        context.saveGState()
        context.addPath(shape)
        context.clip()
        context.setFillColor(NSColor.white.cgColor)
        context.fill(rect)
        context.interpolationQuality = .high
        context.draw(cgImage, in: rect)
        context.restoreGState()

        // 细边框
        context.saveGState()
        context.addPath(shape)
        context.setStrokeColor(NSColor.black.withAlphaComponent(0.10).cgColor)
        context.setLineWidth(1.5 * scale)
        context.strokePath()
        context.restoreGState()

        guard let resultCGImage = context.makeImage() else { return nil }
        let result = NSImage(cgImage: resultCGImage, size: size)
        result.isTemplate = false
        return result
    }
}

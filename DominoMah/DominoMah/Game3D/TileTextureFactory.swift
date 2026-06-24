import UIKit

/// Programmatically draws mahjong tile faces as UIImage textures for SceneKit.
/// Textures are cached by a string key so 80 tiles of the same type share one image.
final class TileTextureFactory {

    static let shared = TileTextureFactory()
    private init() {}

    private var cache: [String: UIImage] = [:]

    // Texture pixel size (portrait, matches 32:48 ≈ 2:3 tile aspect)
    private let texW: CGFloat = 256
    private let texH: CGFloat = 384

    // MARK: - Palette
    private struct Palette {
        static let numberBody   = UIColor(red: 0.97, green: 0.95, blue: 0.91, alpha: 1)
        static let numberInset  = UIColor(red: 0.99, green: 0.98, blue: 0.96, alpha: 1)
        static let numberBorder = UIColor(red: 0.78, green: 0.72, blue: 0.62, alpha: 1)

        static let honorBody    = UIColor(red: 0.10, green: 0.32, blue: 0.14, alpha: 1)
        static let honorInset   = UIColor(red: 0.07, green: 0.24, blue: 0.10, alpha: 1)
        static let gold         = UIColor(red: 0.85, green: 0.67, blue: 0.31, alpha: 1)

        static let flowerBody   = UIColor(red: 0.83, green: 0.33, blue: 0.52, alpha: 1)
        static let flowerInset  = UIColor(red: 0.74, green: 0.24, blue: 0.44, alpha: 1)

        static let man  = UIColor(red: 0.78, green: 0.16, blue: 0.16, alpha: 1)
        static let pin  = UIColor(red: 0.11, green: 0.36, blue: 0.72, alpha: 1)
        static let sou  = UIColor(red: 0.11, green: 0.56, blue: 0.22, alpha: 1)
        static let ink  = UIColor(red: 0.16, green: 0.16, blue: 0.16, alpha: 1)
    }

    // MARK: - Public

    func faceTexture(for type: TileType, faceDown: Bool) -> UIImage {
        let key = faceDown ? "back" : "face_\(type.category.rawValue)_\(type.suit.rawValue)_\(type.value)"
        if let img = cache[key] { return img }
        let img = faceDown ? drawBack() : drawFace(for: type)
        cache[key] = img
        return img
    }

    /// Solid color used for the four thin side faces / edges of a tile.
    func edgeColor(for type: TileType) -> UIColor {
        switch type.category {
        case .number: return UIColor(red: 0.90, green: 0.87, blue: 0.80, alpha: 1)
        case .honor:  return UIColor(red: 0.08, green: 0.26, blue: 0.11, alpha: 1)
        case .flower: return UIColor(red: 0.78, green: 0.28, blue: 0.48, alpha: 1)
        }
    }

    // MARK: - Drawing

    private func renderer() -> UIGraphicsImageRenderer {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: CGSize(width: texW, height: texH), format: format)
    }

    private func drawFace(for type: TileType) -> UIImage {
        switch type.category {
        case .number: return drawNumberFace(type)
        case .honor:  return drawHonorFace(type)
        case .flower: return drawFlowerFace(type)
        }
    }

    private func fillBackground(_ ctx: CGContext, body: UIColor, inset: UIColor, border: UIColor) {
        let full = CGRect(x: 0, y: 0, width: texW, height: texH)
        body.setFill()
        ctx.fill(full)

        // Inset face panel
        let pad: CGFloat = 18
        let insetRect = full.insetBy(dx: pad, dy: pad)
        let path = UIBezierPath(roundedRect: insetRect, cornerRadius: 24)
        inset.setFill()
        path.fill()

        // Border
        border.setStroke()
        path.lineWidth = 6
        path.stroke()
    }

    private func draw(_ text: String, font: UIFont, color: UIColor, center: CGPoint) {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color
        ]
        let s = NSAttributedString(string: text, attributes: attrs)
        let sz = s.size()
        s.draw(at: CGPoint(x: center.x - sz.width / 2, y: center.y - sz.height / 2))
    }

    // MARK: Number tile

    private func drawNumberFace(_ type: TileType) -> UIImage {
        return renderer().image { rctx in
            let ctx = rctx.cgContext
            fillBackground(ctx, body: Palette.numberBody, inset: Palette.numberInset, border: Palette.numberBorder)

            let suitColor: UIColor
            switch type.suit {
            case .man: suitColor = Palette.man
            case .pin: suitColor = Palette.pin
            case .sou: suitColor = Palette.sou
            default:   suitColor = Palette.ink
            }

            // Top numeral (western digit, large)
            draw("\(type.value)", font: UIFont(name: "AvenirNext-Bold", size: 96) ?? .boldSystemFont(ofSize: 96),
                 color: suitColor, center: CGPoint(x: texW/2, y: texH * 0.26))

            // Center dot pattern
            drawDots(ctx, value: type.value, color: suitColor,
                     center: CGPoint(x: texW/2, y: texH * 0.58), boxW: texW * 0.5, boxH: texH * 0.34)

            // Bottom suit character (Chinese)
            let suitChar: String
            switch type.suit {
            case .man: suitChar = "萬"
            case .pin: suitChar = "筒"
            case .sou: suitChar = "條"
            default:   suitChar = ""
            }
            draw(suitChar, font: UIFont(name: "HiraMinProN-W6", size: 44) ?? .systemFont(ofSize: 44),
                 color: suitColor, center: CGPoint(x: texW/2, y: texH * 0.88))
        }
    }

    private func drawDots(_ ctx: CGContext, value: Int, color: UIColor, center: CGPoint, boxW: CGFloat, boxH: CGFloat) {
        let positions = dotGrid(for: value)
        guard !positions.isEmpty else { return }
        let r: CGFloat = 13
        let spanX = boxW / 2
        let spanY = boxH / 2
        color.setFill()
        for p in positions {
            let cx = center.x + p.x * spanX
            let cy = center.y - p.y * spanY
            ctx.fillEllipse(in: CGRect(x: cx - r, y: cy - r, width: r*2, height: r*2))
        }
    }

    private func dotGrid(for value: Int) -> [CGPoint] {
        switch value {
        case 1: return [CGPoint(x: 0, y: 0)]
        case 2: return [CGPoint(x: 0, y: 0.7), CGPoint(x: 0, y: -0.7)]
        case 3: return [CGPoint(x: -0.6, y: 0.7), CGPoint(x: 0, y: 0), CGPoint(x: 0.6, y: -0.7)]
        case 4: return [CGPoint(x: -0.6, y: 0.7), CGPoint(x: 0.6, y: 0.7), CGPoint(x: -0.6, y: -0.7), CGPoint(x: 0.6, y: -0.7)]
        case 5: return [CGPoint(x: -0.6, y: 0.7), CGPoint(x: 0.6, y: 0.7), CGPoint(x: 0, y: 0), CGPoint(x: -0.6, y: -0.7), CGPoint(x: 0.6, y: -0.7)]
        case 6: return [CGPoint(x: -0.6, y: 0.7), CGPoint(x: 0.6, y: 0.7), CGPoint(x: -0.6, y: 0), CGPoint(x: 0.6, y: 0), CGPoint(x: -0.6, y: -0.7), CGPoint(x: 0.6, y: -0.7)]
        case 7: return [CGPoint(x: -0.6, y: 0.8), CGPoint(x: 0.6, y: 0.8), CGPoint(x: 0, y: 0.3), CGPoint(x: -0.6, y: -0.1), CGPoint(x: 0.6, y: -0.1), CGPoint(x: -0.6, y: -0.8), CGPoint(x: 0.6, y: -0.8)]
        case 8: return [CGPoint(x: -0.6, y: 0.8), CGPoint(x: 0, y: 0.8), CGPoint(x: 0.6, y: 0.8), CGPoint(x: -0.6, y: 0), CGPoint(x: 0.6, y: 0), CGPoint(x: -0.6, y: -0.8), CGPoint(x: 0, y: -0.8), CGPoint(x: 0.6, y: -0.8)]
        case 9: return [CGPoint(x: -0.6, y: 0.8), CGPoint(x: 0, y: 0.8), CGPoint(x: 0.6, y: 0.8), CGPoint(x: -0.6, y: 0), CGPoint(x: 0, y: 0), CGPoint(x: 0.6, y: 0), CGPoint(x: -0.6, y: -0.8), CGPoint(x: 0, y: -0.8), CGPoint(x: 0.6, y: -0.8)]
        default: return []
        }
    }

    // MARK: Honor tile

    private func drawHonorFace(_ type: TileType) -> UIImage {
        return renderer().image { _ in
            let ctx = UIGraphicsGetCurrentContext()!
            fillBackground(ctx, body: Palette.honorBody, inset: Palette.honorInset, border: Palette.gold)

            let mainChar: String
            let subChar: String
            switch (type.suit, type.value) {
            case (.wind, 1): mainChar = "東"; subChar = "WIND"
            case (.wind, 2): mainChar = "南"; subChar = "WIND"
            case (.wind, 3): mainChar = "西"; subChar = "WIND"
            case (.wind, 4): mainChar = "北"; subChar = "WIND"
            case (.dragon, 1): mainChar = "中"; subChar = "RED"
            case (.dragon, 2): mainChar = "發"; subChar = "GREEN"
            case (.dragon, 3): mainChar = "白"; subChar = "WHITE"
            default: mainChar = "?"; subChar = ""
            }

            let mainColor: UIColor = (type.suit == .dragon && type.value == 1) ? Palette.man : Palette.gold
            draw(mainChar, font: UIFont(name: "HiraMinProN-W6", size: 150) ?? .systemFont(ofSize: 150),
                 color: mainColor, center: CGPoint(x: texW/2, y: texH * 0.42))
            draw(subChar, font: UIFont(name: "AvenirNext-Bold", size: 30) ?? .boldSystemFont(ofSize: 30),
                 color: Palette.gold.withAlphaComponent(0.85), center: CGPoint(x: texW/2, y: texH * 0.80))
        }
    }

    // MARK: Flower tile

    private func drawFlowerFace(_ type: TileType) -> UIImage {
        return renderer().image { _ in
            let ctx = UIGraphicsGetCurrentContext()!
            fillBackground(ctx, body: Palette.flowerBody, inset: Palette.flowerInset, border: Palette.gold)

            let symbol: String
            let name: String
            switch (type.suit, type.value) {
            case (.flower, 1): symbol = "❀"; name = "PLUM"
            case (.flower, 2): symbol = "✿"; name = "ORCHID"
            case (.flower, 3): symbol = "❁"; name = "BAMBOO"
            case (.flower, 4): symbol = "✾"; name = "MUM"
            case (.season, 1): symbol = "✽"; name = "SPRING"
            case (.season, 2): symbol = "✺"; name = "SUMMER"
            case (.season, 3): symbol = "❉"; name = "AUTUMN"
            case (.season, 4): symbol = "❄"; name = "WINTER"
            default: symbol = "✿"; name = ""
            }

            draw(symbol, font: .systemFont(ofSize: 150),
                 color: .white, center: CGPoint(x: texW/2, y: texH * 0.42))
            draw(name, font: UIFont(name: "AvenirNext-Bold", size: 30) ?? .boldSystemFont(ofSize: 30),
                 color: .white, center: CGPoint(x: texW/2, y: texH * 0.80))
        }
    }

    // MARK: Back face (blind levels)

    private func drawBack() -> UIImage {
        return renderer().image { _ in
            let ctx = UIGraphicsGetCurrentContext()!
            let body = UIColor(red: 0.32, green: 0.30, blue: 0.52, alpha: 1)
            let inset = UIColor(red: 0.26, green: 0.24, blue: 0.46, alpha: 1)
            let border = UIColor(red: 0.55, green: 0.55, blue: 0.78, alpha: 1)
            fillBackground(ctx, body: body, inset: inset, border: border)
            draw("?", font: UIFont(name: "AvenirNext-Bold", size: 120) ?? .boldSystemFont(ofSize: 120),
                 color: UIColor.white.withAlphaComponent(0.55), center: CGPoint(x: texW/2, y: texH/2))
        }
    }
}

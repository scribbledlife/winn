import SwiftUI

struct PixelGridIcon: View {
    let rects: [(Int, Int, Int, Int)]
    var gridSize: Int = 16
    var size: CGFloat = 16

    var body: some View {
        Canvas { context, canvasSize in
            let unitX = canvasSize.width / CGFloat(gridSize)
            let unitY = canvasSize.height / CGFloat(gridSize)
            for (x, y, w, h) in rects {
                let r = CGRect(
                    x: CGFloat(x) * unitX,
                    y: CGFloat(y) * unitY,
                    width: CGFloat(w) * unitX,
                    height: CGFloat(h) * unitY
                )
                context.fill(Path(r), with: .foreground)
            }
        }
        .frame(width: size, height: size)
    }
}

enum PixelIcons {
    static func scale(size: CGFloat = 16) -> some View {
        PixelGridIcon(
            rects: [
                (2, 2, 12, 2), (2, 12, 12, 2), (2, 2, 2, 12), (12, 2, 2, 12),
                (7, 4, 2, 3),
                (4, 9, 2, 2), (7, 9, 2, 2), (10, 9, 2, 2)
            ],
            size: size
        )
    }

    static func timer(size: CGFloat = 16) -> some View {
        PixelGridIcon(
            rects: [
                (6, 1, 4, 2),
                (3, 4, 10, 2), (3, 12, 10, 2), (3, 4, 2, 10), (11, 4, 2, 10),
                (7, 6, 2, 4), (9, 8, 2, 2)
            ],
            size: size
        )
    }

    static func terminal(size: CGFloat = 16) -> some View {
        PixelGridIcon(
            rects: [
                (1, 2, 14, 2), (1, 12, 14, 2), (1, 2, 2, 12), (13, 2, 2, 12),
                (4, 5, 2, 2), (6, 7, 2, 2), (4, 9, 2, 2),
                (8, 10, 4, 2)
            ],
            size: size
        )
    }

    static func gear(size: CGFloat = 16) -> some View {
        PixelGridIcon(
            rects: [
                (7, 1, 2, 2), (7, 13, 2, 2), (1, 7, 2, 2), (13, 7, 2, 2),
                (3, 3, 2, 2), (11, 3, 2, 2), (3, 11, 2, 2), (11, 11, 2, 2),
                (5, 5, 6, 2), (5, 9, 6, 2), (5, 5, 2, 6), (9, 5, 2, 6)
            ],
            size: size
        )
    }

    static func bolt(size: CGFloat = 14) -> some View {
        PixelGridIcon(
            rects: [
                (8, 1, 3, 2), (6, 3, 3, 2), (4, 5, 3, 2),
                (3, 7, 10, 2),
                (8, 9, 3, 2), (6, 11, 3, 2), (4, 13, 3, 2)
            ],
            size: size
        )
    }

    static func check(size: CGFloat = 12) -> some View {
        PixelGridIcon(
            rects: [
                (2, 8, 2, 2), (4, 10, 2, 2), (6, 12, 2, 2),
                (8, 10, 2, 2), (10, 8, 2, 2), (12, 6, 2, 2), (14, 4, 2, 2)
            ],
            size: size
        )
    }

    static func play(size: CGFloat = 13) -> some View {
        PixelGridIcon(
            rects: [
                (4, 2, 2, 12), (6, 3, 2, 10), (8, 4, 2, 8), (10, 6, 2, 4), (12, 7, 2, 2)
            ],
            size: size
        )
    }

    static func pause(size: CGFloat = 13) -> some View {
        PixelGridIcon(
            rects: [(3, 2, 4, 12), (9, 2, 4, 12)],
            size: size
        )
    }

    static func reset(size: CGFloat = 13) -> some View {
        PixelGridIcon(
            rects: [
                (4, 3, 8, 2), (2, 5, 2, 6), (12, 5, 2, 4),
                (4, 11, 7, 2), (10, 2, 2, 2), (10, 6, 2, 2)
            ],
            size: size
        )
    }

    static func send(size: CGFloat = 14) -> some View {
        PixelGridIcon(
            rects: [
                (2, 7, 8, 2), (8, 5, 2, 2), (10, 3, 2, 2),
                (10, 7, 4, 2), (8, 9, 2, 2), (10, 11, 2, 2),
                (6, 3, 4, 2), (6, 11, 4, 2)
            ],
            size: size
        )
    }
}

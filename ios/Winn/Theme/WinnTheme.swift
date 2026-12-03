import SwiftUI
import UIKit

enum WinnColor {
    static let black = Color(red: 0, green: 0, blue: 0)
    static let surface = Color(red: 8 / 255, green: 8 / 255, blue: 8 / 255)
    static let surface2 = Color(red: 17 / 255, green: 17 / 255, blue: 17 / 255)
    static let border = Color(red: 34 / 255, green: 34 / 255, blue: 34 / 255)
    static let borderHi = Color(red: 58 / 255, green: 58 / 255, blue: 58 / 255)
    static let text = Color.white
    static let muted = Color(red: 120 / 255, green: 120 / 255, blue: 120 / 255)
    static let green = Color(red: 0, green: 1, blue: 102 / 255)
    static let greenDim = Color(red: 0, green: 1, blue: 102 / 255).opacity(0.12)
    static let amber = Color(red: 1, green: 184 / 255, blue: 0)
    static let amberDim = Color(red: 1, green: 184 / 255, blue: 0).opacity(0.12)
    static let red = Color(red: 1, green: 59 / 255, blue: 48 / 255)
}

enum WinnFont {
    static func pixel(_ size: CGFloat, bold: Bool = false) -> Font {
        let name = bold ? "Silkscreen-Bold" : "Silkscreen-Regular"
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size)
        }
        return .system(size: size, weight: bold ? .bold : .regular, design: .monospaced)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}

struct PixelCornerTicks: View {
    var color: Color = WinnColor.green
    var length: CGFloat = 6
    var thickness: CGFloat = 2

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            Path { path in
                // Top-left
                path.addRect(CGRect(x: 0, y: 0, width: length, height: thickness))
                path.addRect(CGRect(x: 0, y: 0, width: thickness, height: length))
                // Top-right
                path.addRect(CGRect(x: w - length, y: 0, width: length, height: thickness))
                path.addRect(CGRect(x: w - thickness, y: 0, width: thickness, height: length))
                // Bottom-left
                path.addRect(CGRect(x: 0, y: h - thickness, width: length, height: thickness))
                path.addRect(CGRect(x: 0, y: h - length, width: thickness, height: length))
                // Bottom-right
                path.addRect(CGRect(x: w - length, y: h - thickness, width: length, height: thickness))
                path.addRect(CGRect(x: w - thickness, y: h - length, width: thickness, height: length))
            }
            .fill(color)
        }
        .allowsHitTesting(false)
    }
}

struct PixelCard<Content: View>: View {
    var borderColor: Color = WinnColor.border
    var backgroundColor: Color = WinnColor.surface
    var showCornerTicks: Bool = false
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            content()
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(backgroundColor)
        .overlay(
            Rectangle()
                .stroke(borderColor, lineWidth: 1)
        )
        .overlay {
            if showCornerTicks {
                PixelCornerTicks()
            }
        }
    }
}

struct PixelButtonStyle: ButtonStyle {
    enum Variant {
        case primary
        case amber
        case ghost
        case danger
    }

    var variant: Variant = .ghost
    var fullWidth: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(WinnFont.mono(11, weight: .bold))
            .tracking(0.6)
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .frame(maxWidth: fullWidth ? .infinity : nil)
            .foregroundStyle(foreground)
            .background(background)
            .overlay(
                Rectangle()
                    .stroke(border, lineWidth: 1)
            )
            .offset(y: configuration.isPressed ? 1 : 0)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch variant {
        case .primary, .amber: return .black
        case .ghost: return .white
        case .danger: return WinnColor.red
        }
    }

    private var background: Color {
        switch variant {
        case .primary: return WinnColor.green
        case .amber: return WinnColor.amber
        case .ghost: return Color(red: 12 / 255, green: 12 / 255, blue: 12 / 255)
        case .danger: return .clear
        }
    }

    private var border: Color {
        switch variant {
        case .primary: return WinnColor.green
        case .amber: return WinnColor.amber
        case .ghost: return WinnColor.borderHi
        case .danger: return WinnColor.red.opacity(0.45)
        }
    }
}

struct BlinkingLED: View {
    var color: Color = WinnColor.green
    var size: CGFloat = 6
    @State private var lit = true

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(width: size, height: size)
            .opacity(lit ? 1.0 : 0.25)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    lit = false
                }
            }
    }
}

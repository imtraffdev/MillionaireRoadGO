import SwiftUI
import UIKit
import AudioToolbox

struct MillionaireRoadHeader: View {
    var title: String
    var subtitle: String
    var balance: String

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 25, weight: .black))
                    .lineLimit(2)
                    .minimumScaleFactor(0.68)
                Text(subtitle)
                    .font(.system(size: 11, weight: .heavy))
                    .tracking(1.2)
                    .foregroundStyle(MillionaireRoadTheme.cyan)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                MillionaireRoadCurrencyPill(balance: balance)
            }
        }
    }
}

struct MillionaireRoadCurrencyPill: View {
    var balance: String

    var body: some View {
        HStack(spacing: 7) {
            Image(systemName: "dollarsign.circle.fill")
            Text(balance)
                .lineLimit(1)
                .minimumScaleFactor(0.58)
        }
        .font(.system(size: 12, weight: .black))
        .foregroundStyle(MillionaireRoadTheme.abyss)
        .frame(width: 118)
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .background(MillionaireRoadTheme.gold, in: Capsule())
    }
}

struct MillionaireRoadPanelModifier: ViewModifier {
    var cornerRadius: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .background(MillionaireRoadTheme.panel.opacity(0.94), in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(MillionaireRoadTheme.line, lineWidth: 1))
    }
}

extension View {
    func MillionaireRoadPanel(cornerRadius: CGFloat = 18) -> some View {
        modifier(MillionaireRoadPanelModifier(cornerRadius: cornerRadius))
    }

    func MillionaireRoadInputSurface() -> some View {
        padding(13)
            .background(MillionaireRoadTheme.raised, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(MillionaireRoadTheme.line, lineWidth: 1))
    }
}

struct MillionaireRoadPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .black))
            .foregroundStyle(MillionaireRoadTheme.abyss)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                LinearGradient(
                    colors: [
                        MillionaireRoadTheme.gold.opacity(configuration.isPressed ? 0.72 : 1),
                        MillionaireRoadTheme.orange.opacity(configuration.isPressed ? 0.76 : 1)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 14)
            )
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.white.opacity(0.28), lineWidth: 1))
    }
}

struct MillionaireRoadSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .black))
            .foregroundStyle(MillionaireRoadTheme.frost)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(configuration.isPressed ? MillionaireRoadTheme.asphalt.opacity(0.72) : MillionaireRoadTheme.raised, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(MillionaireRoadTheme.line, lineWidth: 1))
    }
}

struct MillionaireRoadSmallPill: View {
    var text: String
    var color: Color = MillionaireRoadTheme.cyan

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .black))
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(color.opacity(0.15), in: Capsule())
    }
}

struct MillionaireRoadToastView: View {
    var text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .bold))
            .foregroundStyle(MillionaireRoadTheme.frost)
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(Color.black.opacity(0.82), in: Capsule())
            .overlay(Capsule().stroke(MillionaireRoadTheme.line))
    }
}

struct MillionaireRoadModalShell<Content: View>: View {
    var title: String
    var onClose: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        ZStack {
            Color.black.opacity(0.58).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(title)
                        .font(.system(size: 22, weight: .black))
                    Spacer()
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .black))
                            .foregroundStyle(MillionaireRoadTheme.frost)
                            .frame(width: 34, height: 34)
                            .background(Color.white.opacity(0.10), in: Circle())
                    }
                    .buttonStyle(.plain)
                }
                content
            }
            .padding(18)
            .MillionaireRoadPanel(cornerRadius: 22)
            .padding(18)
        }
    }
}

enum MillionaireRoadSound {
    static func MillionaireRoadPlay(_ id: SystemSoundID, enabled: Bool) {
        guard enabled else { return }
        AudioServicesPlaySystemSound(id)
    }
}

enum MillionaireRoadHaptics {
    static func MillionaireRoadTap(enabled: Bool = true) {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func MillionaireRoadSuccess(enabled: Bool = true) {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}

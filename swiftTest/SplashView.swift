import SwiftUI

struct SplashView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var isIconVisible = false
    @State private var isTextVisible = false
    @State private var isAmbientAnimated = false

    private var backgroundGradient: [Color] {
        colorScheme == .dark
        ? [Color(red: 0.08, green: 0.09, blue: 0.12), Color(red: 0.12, green: 0.14, blue: 0.18)]
        : [Color.white, Color(red: 0.94, green: 0.95, blue: 0.98)]
    }

    private var iconCardFill: Color {
        colorScheme == .dark ? Color.white.opacity(0.08) : Color.black
    }

    private var iconCardStroke: Color {
        colorScheme == .dark ? .white.opacity(0.12) : .white.opacity(0.3)
    }

    private var textCardFill: Color {
        colorScheme == .dark ? Color.white.opacity(0.06) : Color.white.opacity(0.72)
    }

    private var textCardStroke: Color {
        colorScheme == .dark ? .white.opacity(0.1) : .white.opacity(0.42)
    }

    private var glowColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.08) : Color(red: 0.76, green: 0.8, blue: 0.95).opacity(0.28)
    }

    private var secondaryGlowColor: Color {
        colorScheme == .dark ? Color(red: 0.58, green: 0.64, blue: 0.88).opacity(0.12) : Color.white.opacity(0.42)
    }

    private var topWashColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.04) : Color.white.opacity(0.24)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: backgroundGradient,
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .overlay(alignment: .top) {
                LinearGradient(
                    colors: [topWashColor, .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 240)
                .ignoresSafeArea()
            }

            Circle()
                .fill(glowColor)
                .frame(width: 280, height: 280)
                .scaleEffect(isAmbientAnimated ? 1.06 : 0.98)
                .opacity(isAmbientAnimated ? 1 : 0.92)
                .blur(radius: 70)
                .offset(y: -24)

            Circle()
                .fill(secondaryGlowColor)
                .frame(width: 220, height: 220)
                .scaleEffect(isAmbientAnimated ? 0.98 : 1.05)
                .opacity(isAmbientAnimated ? 0.85 : 1)
                .blur(radius: 58)
                .offset(x: 44, y: -78)

            VStack(spacing: 22) {
                ZStack {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(iconCardFill)
                        .overlay(
                            LinearGradient(
                                colors: [Color.white.opacity(colorScheme == .dark ? 0.04 : 0.2), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 30, style: .continuous)
                                .strokeBorder(iconCardStroke, lineWidth: 1)
                        )
                        .overlay(alignment: .top) {
                            RoundedRectangle(cornerRadius: 30, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(colorScheme == .dark ? 0.04 : 0.16), .clear],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: 34)
                                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                        }
                        .frame(width: 104, height: 104)
                        .shadow(color: .black.opacity(colorScheme == .dark ? 0.28 : 0.14), radius: 24, y: 12)
                        .shadow(color: .white.opacity(colorScheme == .dark ? 0.03 : 0.14), radius: 10, y: -2)

                    Image(systemName: "checklist.checked")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .opacity(isIconVisible ? 1 : 0)
                .scaleEffect(isIconVisible ? 1 : 0.95)
                .offset(y: isIconVisible ? (isAmbientAnimated ? -1 : 1) : 12)
                .animation(.spring(response: 0.56, dampingFraction: 0.84), value: isIconVisible)
                .animation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true), value: isAmbientAnimated)

                VStack(spacing: 10) {
                    Text("待办清单")
                        .font(.system(size: 30, weight: .bold, design: .rounded))

                    Text("用简洁、平静的方式，专注真正重要的事。")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: 290)
                .padding(.horizontal, 24)
                .padding(.vertical, 20)
                .background(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .fill(textCardFill)
                        .overlay(
                            LinearGradient(
                                colors: [Color.white.opacity(colorScheme == .dark ? 0.025 : 0.2), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        )
                        .overlay(alignment: .top) {
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(colorScheme == .dark ? 0.03 : 0.12), .clear],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: 28)
                                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(textCardStroke, lineWidth: 1)
                )
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.18 : 0.06), radius: 18, y: 10)
                .shadow(color: .white.opacity(colorScheme == .dark ? 0.025 : 0.1), radius: 8, y: -1)
                .opacity(isTextVisible ? 1 : 0)
                .offset(y: isTextVisible ? 0 : 14)
                .animation(.easeInOut(duration: 0.48), value: isTextVisible)
            }
            .padding(.horizontal, 28)
        }
        .task {
            guard !isAmbientAnimated else { return }
            isAmbientAnimated = true
            try? await Task.sleep(for: .milliseconds(70))
            isIconVisible = true
            try? await Task.sleep(for: .milliseconds(140))
            isTextVisible = true
        }
    }
}

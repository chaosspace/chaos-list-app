import SwiftUI

struct TaskHeaderView: View {
    let greetingTitle: String
    let activeCount: Int
    let dueSoonCount: Int
    let completedCount: Int
    let colorScheme: ColorScheme
    let headerStrokeColor: Color
    let isCollapsed: Bool
    let onGreetingTap: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: isCollapsed ? 0 : 18) {
            greetingView

            if !isCollapsed {
                Text("专注今天最重要的事。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .transition(.opacity.combined(with: .move(edge: .top)))

                HStack(spacing: 14) {
                    statCard(value: activeCount, title: "进行中", symbol: "sparkles")
                    statCard(value: dueSoonCount, title: "将截止", symbol: "calendar.badge.clock", tint: .orange)
                    statCard(value: completedCount, title: "已完成", symbol: "checkmark.circle.fill")
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: isCollapsed ? 22 : 28, style: .continuous)
                .fill(colorScheme == .dark ? Color.white.opacity(0.06) : Color.white.opacity(0.72))
                .overlay(
                    LinearGradient(
                        colors: [Color.white.opacity(colorScheme == .dark ? 0.02 : 0.18), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: isCollapsed ? 22 : 28, style: .continuous))
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: isCollapsed ? 22 : 28, style: .continuous)
                .strokeBorder(headerStrokeColor, lineWidth: 1)
        )
        .shadow(color: colorScheme == .dark ? .black.opacity(isCollapsed ? 0.2 : 0.28) : .black.opacity(isCollapsed ? 0.04 : 0.06), radius: isCollapsed ? 12 : 18, y: isCollapsed ? 6 : 10)
        .animation(.spring(response: 0.32, dampingFraction: 0.86), value: isCollapsed)
    }

    private var greetingView: some View {
        Group {
            if isCollapsed {
                Button(action: onGreetingTap) {
                    Text(greetingTitle)
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("展开欢迎卡片")
            } else {
                Text(greetingTitle)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.primary)
            }
        }
    }

    private func statCard(value: Int, title: String, symbol: String, tint: Color = .secondary) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol)
                .font(.headline)
                .foregroundStyle(tint)

            Text("\(value)")
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)

            Text(title)
                .font(.footnote.weight(.medium))
                .foregroundStyle(tint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(colorScheme == .dark ? Color.white.opacity(0.04) : Color(uiColor: .secondarySystemBackground).opacity(0.9))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(tint.opacity(colorScheme == .dark ? 0.22 : 0.16), lineWidth: tint == .secondary ? 0 : 1)
        )
    }
}

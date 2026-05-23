import SwiftUI

struct TaskEmptyStateView: View {
    let filter: TaskFilter
    let colorScheme: ColorScheme

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: filter.emptySymbol)
                .font(.system(size: 34, weight: .medium))
                .foregroundStyle(.secondary)

            Text(filter.emptyTitle)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            Text(filter.emptyMessage)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .padding(.vertical, 44)
        .padding(.horizontal, 24)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color(uiColor: .secondarySystemBackground))
        )
    }
}

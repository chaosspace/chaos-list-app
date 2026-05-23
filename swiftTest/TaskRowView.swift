import SwiftUI

struct TaskRowView: View {
    let item: Item
    let colorScheme: ColorScheme
    let completedCardFillColor: Color
    let cardFillColor: Color
    let outlineColor: Color
    let shadowColor: Color
    let onToggleCompletion: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button {
                onToggleCompletion()
            } label: {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(item.isCompleted ? Color.green : Color.secondary)
            }
            .buttonStyle(.plain)

            Button {
                onEdit()
            } label: {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top, spacing: 10) {
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(item.isCompleted ? .secondary : .primary)
                                .strikethrough(item.isCompleted, color: .secondary)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            if let dueDateLabel = TaskPresentationHelpers.dueDateLabel(for: item) {
                                dueDateBadge(text: dueDateLabel.text, tint: dueDateLabel.color)
                            }
                        }

                        HStack(spacing: 8) {
                            priorityBadge

                            Text(item.isCompleted ? TaskPresentationHelpers.completionText(for: item) : TaskPresentationHelpers.creationText(for: item))
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                    }

                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
            .buttonStyle(.plain)

            Spacer(minLength: 0)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(item.isCompleted ? completedCardFillColor : cardFillColor)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(outlineColor, lineWidth: 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: shadowColor, radius: 14, y: 8)
        .contextMenu {
            Button(item.isCompleted ? "标记为未完成" : "标记为完成") {
                onToggleCompletion()
            }

            Button("编辑") {
                onEdit()
            }

            Button("删除", role: .destructive) {
                onDelete()
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button("删除", role: .destructive) {
                onDelete()
            }
        }
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button(item.isCompleted ? "恢复" : "完成") {
                onToggleCompletion()
            }
            .tint(item.isCompleted ? .gray : .green)
        }
    }

    private var priorityBadge: some View {
        let priority = TaskPriority(rawValue: item.priority) ?? .medium

        return HStack(spacing: 6) {
            Circle()
                .fill(priority.color)
                .frame(width: 8, height: 8)

            Text(priority.title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(priority.color)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(priority.color.opacity(colorScheme == .dark ? 0.2 : 0.12), in: Capsule())
    }

    private func dueDateBadge(text: String, tint: Color) -> some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .foregroundStyle(tint)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(tint.opacity(colorScheme == .dark ? 0.18 : 0.1), in: Capsule())
    }
}

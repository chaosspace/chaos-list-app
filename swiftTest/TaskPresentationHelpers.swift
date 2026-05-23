import SwiftUI

enum TaskPresentationHelpers {
    nonisolated static func taskSort(_ lhs: Item, _ rhs: Item) -> Bool {
        if lhs.isCompleted != rhs.isCompleted {
            return !lhs.isCompleted
        }

        if !lhs.isCompleted && !rhs.isCompleted {
            switch (lhs.dueDate, rhs.dueDate) {
            case let (left?, right?) where left != right:
                return left < right
            case (.some, nil):
                return true
            case (nil, .some):
                return false
            default:
                break
            }
        }

        if lhs.priority != rhs.priority {
            return lhs.priority > rhs.priority
        }

        if lhs.isCompleted {
            return (lhs.completedAt ?? lhs.createdAt) > (rhs.completedAt ?? rhs.createdAt)
        }

        return lhs.createdAt > rhs.createdAt
    }

    nonisolated static func isDueSoon(_ item: Item) -> Bool {
        guard !item.isCompleted, let dueDate = item.dueDate else {
            return false
        }

        let now = Date()
        guard dueDate > now else {
            return false
        }

        return dueDate <= now.addingTimeInterval(24 * 60 * 60)
    }

    nonisolated static func dueSoonSort(_ lhs: Item, _ rhs: Item) -> Bool {
        switch (lhs.dueDate, rhs.dueDate) {
        case let (left?, right?) where left != right:
            return left < right
        default:
            return taskSort(lhs, rhs)
        }
    }

    nonisolated static func sectionKind(for item: Item) -> TaskSectionKind {
        if item.isCompleted {
            return .completed
        }

        guard let dueDate = item.dueDate else {
            return .noDueDate
        }

        let calendar = Calendar.current
        if calendar.isDateInToday(dueDate) {
            return .today
        }

        if dueDate < calendar.startOfDay(for: .now) {
            return .overdue
        }

        return .upcoming
    }

    nonisolated static func dueDateLabel(for item: Item) -> DueDateLabel? {
        guard let dueDate = item.dueDate else { return nil }
        let calendar = Calendar.current

        if item.isCompleted {
            return DueDateLabel(text: dueDate.formatted(date: .abbreviated, time: .shortened), color: .secondary)
        }

        if calendar.isDateInToday(dueDate) {
            return DueDateLabel(text: "今天", color: .blue)
        }

        if dueDate < calendar.startOfDay(for: .now) {
            return DueDateLabel(text: "已逾期", color: .red)
        }

        return DueDateLabel(text: dueDate.formatted(date: .abbreviated, time: .omitted), color: .teal)
    }

    nonisolated static func creationText(for item: Item) -> String {
        "创建于 \(item.createdAt.formatted(date: .abbreviated, time: .omitted))"
    }

    nonisolated static func completionText(for item: Item) -> String {
        guard let completedAt = item.completedAt else {
            return "已完成"
        }

        return "完成于 \(completedAt.formatted(date: .abbreviated, time: .omitted))"
    }

    nonisolated static var greetingTitle: String {
        let hour = Calendar.current.component(.hour, from: .now)

        switch hour {
        case 5..<12:
            return "早上好"
        case 12..<18:
            return "下午好"
        default:
            return "晚上好"
        }
    }
}

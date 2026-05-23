import SwiftUI
import SwiftData

struct DueDateLabel {
    let text: String
    let color: Color
}

struct TaskSection: Identifiable {
    let kind: TaskSectionKind
    let items: [Item]

    var id: String { kind.rawValue }
}

enum TaskSectionKind: String, CaseIterable {
    case overdue
    case today
    case upcoming
    case noDueDate
    case completed

    static var activeCases: [TaskSectionKind] {
        [.overdue, .today, .upcoming, .noDueDate]
    }

    var title: String {
        switch self {
        case .overdue:
            return "已逾期"
        case .today:
            return "今天"
        case .upcoming:
            return "即将到来"
        case .noDueDate:
            return "未设置日期"
        case .completed:
            return "已完成"
        }
    }
}

enum TaskFilter: String, CaseIterable, Identifiable {
    case all
    case active
    case soon
    case done

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all:
            return "All"
        case .active:
            return "Active"
        case .soon:
            return "Soon"
        case .done:
            return "Done"
        }
    }

    var emptyTitle: String {
        switch self {
        case .all:
            return "这里还没有任务"
        case .active:
            return "当前没有进行中的任务"
        case .soon:
            return "没有即将截止的任务"
        case .done:
            return "还没有已完成任务"
        }
    }

    var emptyMessage: String {
        switch self {
        case .all:
            return "先从一件小事开始，慢慢建立今天的节奏。"
        case .active:
            return "你当前没有进行中的任务，享受这份从容\n或者添加下一个重点事项。"
        case .soon:
            return "未来 24 小时内需要优先处理的任务，会显示在这里。"
        case .done:
            return "完成的任务会显示在这里。"
        }
    }

    var emptySymbol: String {
        switch self {
        case .all:
            return "square.and.pencil"
        case .active:
            return "sparkles"
        case .soon:
            return "calendar.badge.clock"
        case .done:
            return "checkmark.seal"
        }
    }
}

enum TaskPriority: Int, CaseIterable, Identifiable {
    case low = 0
    case medium = 1
    case high = 2

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .low:
            return "低"
        case .medium:
            return "中"
        case .high:
            return "高"
        }
    }

    var color: Color {
        switch self {
        case .low:
            return .gray
        case .medium:
            return .blue
        case .high:
            return .orange
        }
    }
}

enum TaskEditorMode: Identifiable {
    case create
    case edit(Item)

    var id: String {
        switch self {
        case .create:
            return "create"
        case .edit(let item):
            return "edit-\(item.persistentModelID)"
        }
    }

    var title: String {
        switch self {
        case .create:
            return "新建任务"
        case .edit:
            return "编辑任务"
        }
    }

    var confirmTitle: String {
        switch self {
        case .create:
            return "添加"
        case .edit:
            return "保存"
        }
    }
}

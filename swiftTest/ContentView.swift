import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Query private var items: [Item]

    @State private var selectedFilter: TaskFilter = .all
    @State private var editorMode: TaskEditorMode?
    @State private var draftTitle = ""
    @State private var draftPriority: TaskPriority = .medium
    @State private var hasDueDate = false
    @State private var draftDueDate = Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: .now) ?? .now
    @State private var isHeaderCollapsed = false
    @State private var lastScrollOffset: CGFloat = 0
    @State private var accumulatedUpwardScroll: CGFloat = 0
    @State private var accumulatedDownwardScroll: CGFloat = 0
    @State private var hasInitializedScrollTracking = false

    private var filteredItems: [Item] {
        let sortedItems = items.sorted(by: TaskPresentationHelpers.taskSort)

        switch selectedFilter {
        case .all:
            return sortedItems
        case .active:
            return sortedItems.filter { !$0.isCompleted }
        case .soon:
            return sortedItems
                .filter(TaskPresentationHelpers.isDueSoon)
                .sorted(by: TaskPresentationHelpers.dueSoonSort)
        case .done:
            return sortedItems.filter { $0.isCompleted }
        }
    }

    private var groupedItems: [TaskSection] {
        let source = filteredItems

        switch selectedFilter {
        case .done:
            let completed = source.sorted { lhs, rhs in
                (lhs.completedAt ?? lhs.createdAt) > (rhs.completedAt ?? rhs.createdAt)
            }
            return completed.isEmpty ? [] : [TaskSection(kind: .completed, items: completed)]
        case .all, .active, .soon:
            let activeItems = source.filter { !$0.isCompleted }
            let completedItems = selectedFilter == .all ? source.filter { $0.isCompleted } : []

            var sections = TaskSectionKind.activeCases.compactMap { kind -> TaskSection? in
                let bucketItems = activeItems.filter { TaskPresentationHelpers.sectionKind(for: $0) == kind }
                return bucketItems.isEmpty ? nil : TaskSection(kind: kind, items: bucketItems.sorted(by: TaskPresentationHelpers.taskSort))
            }

            if !completedItems.isEmpty {
                let sortedCompleted = completedItems.sorted { lhs, rhs in
                    (lhs.completedAt ?? lhs.createdAt) > (rhs.completedAt ?? rhs.createdAt)
                }
                sections.append(TaskSection(kind: .completed, items: sortedCompleted))
            }

            return sections
        }
    }

    private var activeCount: Int {
        items.filter { !$0.isCompleted }.count
    }

    private var completedCount: Int {
        items.filter(\.isCompleted).count
    }

    private var dueSoonCount: Int {
        items.filter(TaskPresentationHelpers.isDueSoon).count
    }

    private var backgroundGradient: [Color] {
        if colorScheme == .dark {
            return [Color(red: 0.08, green: 0.09, blue: 0.12), Color(red: 0.12, green: 0.14, blue: 0.18)]
        }

        return [Color(uiColor: .systemBackground), Color(uiColor: .secondarySystemBackground)]
    }

    private var headerStrokeColor: Color {
        colorScheme == .dark ? .white.opacity(0.12) : .white.opacity(0.45)
    }

    private var cardFillColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.05) : Color(uiColor: .systemBackground).opacity(0.92)
    }

    private var completedCardFillColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.035) : Color(uiColor: .systemBackground).opacity(0.72)
    }

    private var outlineColor: Color {
        colorScheme == .dark ? .white.opacity(0.08) : .black.opacity(0.05)
    }

    private var shadowColor: Color {
        colorScheme == .dark ? .black.opacity(0.24) : .black.opacity(0.04)
    }

    private var ctaGradient: [Color] {
        colorScheme == .dark
        ? [Color(red: 0.18, green: 0.2, blue: 0.28), Color(red: 0.1, green: 0.12, blue: 0.18)]
        : [Color.black, Color.gray.opacity(0.85)]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: backgroundGradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(alignment: .leading, spacing: 18) {
                    headerCard
                        .contentShape(Rectangle())
                        .highPriorityGesture(
                            DragGesture(minimumDistance: 12)
                                .onEnded { value in
                                    guard !groupedItems.isEmpty else { return }
                                    guard !isHeaderCollapsed else { return }
                                    guard value.translation.height < -18 else { return }

                                    resetHeaderScrollState(showHeader: false)
                                    withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                                        isHeaderCollapsed = true
                                    }
                                }
                        )

                    filterPicker
                    scrollableTaskSection
                }
                .animation(.spring(response: 0.32, dampingFraction: 0.86), value: isHeaderCollapsed)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 12)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .safeAreaInset(edge: .bottom) {
                addTaskBar
            }
        }
        .sheet(item: $editorMode) { mode in
            NavigationStack {
                taskEditor(mode: mode)
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
        .onChange(of: selectedFilter) {
            resetHeaderScrollState(showHeader: true)
        }
        .onChange(of: groupedItems.isEmpty) { _, isEmpty in
            if isEmpty {
                resetHeaderScrollState(showHeader: true)
            }
        }
    }

    private var headerCard: some View {
        TaskHeaderView(
            greetingTitle: TaskPresentationHelpers.greetingTitle,
            activeCount: activeCount,
            dueSoonCount: dueSoonCount,
            completedCount: completedCount,
            colorScheme: colorScheme,
            headerStrokeColor: headerStrokeColor,
            isCollapsed: isHeaderCollapsed,
            onGreetingTap: {
                guard isHeaderCollapsed else { return }
                resetHeaderScrollState(showHeader: true)
                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                    isHeaderCollapsed = false
                }
            }
        )
    }

    private var filterPicker: some View {
        Picker("分类", selection: $selectedFilter) {
            ForEach(TaskFilter.allCases) { filter in
                Text(filter.title).tag(filter)
            }
        }
        .pickerStyle(.segmented)
    }

    private var scrollableTaskSection: some View {
        ScrollView(showsIndicators: false) {
            scrollOffsetReader

            taskSection
                .padding(.top, 6)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, minHeight: 0, alignment: .top)
        }
        .coordinateSpace(name: "taskScroll")
        .onPreferenceChange(TaskScrollOffsetKey.self, perform: handleScrollOffset)
        .scrollDisabled(groupedItems.isEmpty)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    @ViewBuilder
    private var taskSection: some View {
        if groupedItems.isEmpty {
            emptyState
        } else {
            LazyVStack(alignment: .leading, spacing: 22) {
                ForEach(groupedItems) { section in
                    VStack(alignment: .leading, spacing: 12) {
                        Text(section.kind.title)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 4)

                        LazyVStack(spacing: 14) {
                            ForEach(section.items) { item in
                                taskRow(item)
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var emptyState: some View {
        TaskEmptyStateView(filter: selectedFilter, colorScheme: colorScheme)
    }

    private var scrollOffsetReader: some View {
        GeometryReader { proxy in
            Color.clear
                .preference(key: TaskScrollOffsetKey.self, value: proxy.frame(in: .named("taskScroll")).minY)
        }
        .frame(height: 0)
    }

    private func taskRow(_ item: Item) -> some View {
        TaskRowView(
            item: item,
            colorScheme: colorScheme,
            completedCardFillColor: completedCardFillColor,
            cardFillColor: cardFillColor,
            outlineColor: outlineColor,
            shadowColor: shadowColor,
            onToggleCompletion: { toggleCompletion(for: item) },
            onEdit: { presentEditSheet(for: item) },
            onDelete: { delete(item) }
        )
    }

    private var addTaskBar: some View {
        AddTaskBarView(
            ctaGradient: ctaGradient,
            colorScheme: colorScheme,
            action: presentCreateSheet
        )
    }

    private func taskEditor(mode: TaskEditorMode) -> some View {
        TaskEditorView(
            mode: mode,
            draftTitle: $draftTitle,
            draftPriority: $draftPriority,
            hasDueDate: $hasDueDate,
            draftDueDate: $draftDueDate,
            onCancel: { editorMode = nil },
            onSave: { save(mode: mode) },
            onAppear: { configureDraft(for: mode) }
        )
    }

    private func presentCreateSheet() {
        draftTitle = ""
        draftPriority = .medium
        hasDueDate = false
        draftDueDate = Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: .now) ?? .now
        editorMode = .create
    }

    private func handleScrollOffset(_ offset: CGFloat) {
        guard !groupedItems.isEmpty else {
            resetHeaderScrollState(showHeader: true)
            return
        }

        guard hasInitializedScrollTracking else {
            hasInitializedScrollTracking = true
            lastScrollOffset = offset
            return
        }

        let delta = offset - lastScrollOffset
        lastScrollOffset = offset

        guard abs(delta) > 1 else { return }

        if offset > -12 {
            if isHeaderCollapsed {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                    isHeaderCollapsed = false
                }
            }
            accumulatedUpwardScroll = 0
            accumulatedDownwardScroll = 0
            return
        }

        if delta < 0 {
            accumulatedUpwardScroll += -delta
            accumulatedDownwardScroll = 0

            guard !isHeaderCollapsed, offset < -18, accumulatedUpwardScroll > 20 else { return }

            withAnimation(.spring(response: 0.32, dampingFraction: 0.86)) {
                isHeaderCollapsed = true
            }
            accumulatedUpwardScroll = 0
        } else {
            accumulatedDownwardScroll += delta
            accumulatedUpwardScroll = 0
        }
    }

    private func resetHeaderScrollState(showHeader: Bool) {
        if showHeader {
            isHeaderCollapsed = false
        }
        lastScrollOffset = 0
        accumulatedUpwardScroll = 0
        accumulatedDownwardScroll = 0
        hasInitializedScrollTracking = false
    }

    private func presentEditSheet(for item: Item) {
        draftTitle = item.title
        draftPriority = TaskPriority(rawValue: item.priority) ?? .medium
        hasDueDate = item.dueDate != nil
        draftDueDate = item.dueDate ?? (Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: .now) ?? .now)
        editorMode = .edit(item)
    }

    private func configureDraft(for mode: TaskEditorMode) {
        switch mode {
        case .create:
            if draftTitle.isEmpty {
                draftPriority = .medium
                hasDueDate = false
                draftDueDate = Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: .now) ?? .now
            }
        case .edit(let item):
            draftTitle = item.title
            draftPriority = TaskPriority(rawValue: item.priority) ?? .medium
            hasDueDate = item.dueDate != nil
            draftDueDate = item.dueDate ?? (Calendar.current.date(bySettingHour: 18, minute: 0, second: 0, of: .now) ?? .now)
        }
    }

    private func save(mode: TaskEditorMode) {
        let title = draftTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
            switch mode {
            case .create:
                let item = Item(
                    title: title,
                    dueDate: hasDueDate ? draftDueDate : nil,
                    priority: draftPriority.rawValue
                )
                modelContext.insert(item)
            case .edit(let item):
                item.title = title
                item.priority = draftPriority.rawValue
                item.dueDate = hasDueDate ? draftDueDate : nil
            }
        }

        editorMode = nil
    }

    private func toggleCompletion(for item: Item) {
        withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) {
            item.isCompleted.toggle()
            item.completedAt = item.isCompleted ? .now : nil
        }
    }

    private func delete(_ item: Item) {
        withAnimation(.easeInOut(duration: 0.2)) {
            modelContext.delete(item)
        }
    }

}

#Preview("Populated") {
    let container = try! ModelContainer(for: Item.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let context = container.mainContext

    context.insert(Item(title: "准备本周设计评审", dueDate: .now.addingTimeInterval(-3_600), priority: TaskPriority.high.rawValue))
    context.insert(Item(title: "润色新版本的引导文案", dueDate: .now, priority: TaskPriority.medium.rawValue))
    context.insert(Item(title: "规划下一次迭代待办", dueDate: .now.addingTimeInterval(86_400), priority: TaskPriority.medium.rawValue))
    context.insert(Item(title: "阅读设计文档", priority: TaskPriority.low.rawValue))

    let completed = Item(
        title: "与团队同步本周优先级",
        isCompleted: true,
        createdAt: .now.addingTimeInterval(-86_400),
        completedAt: .now,
        dueDate: .now.addingTimeInterval(-43_200),
        priority: TaskPriority.low.rawValue
    )
    context.insert(completed)

    return ContentView()
        .modelContainer(container)
}

#Preview("Empty") {
    ContentView()
        .modelContainer(for: Item.self, inMemory: true)
}

private struct TaskScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

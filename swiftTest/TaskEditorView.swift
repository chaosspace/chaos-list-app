import SwiftUI

struct TaskEditorView: View {
    let mode: TaskEditorMode
    @Binding var draftTitle: String
    @Binding var draftPriority: TaskPriority
    @Binding var hasDueDate: Bool
    @Binding var draftDueDate: Date
    let onCancel: () -> Void
    let onSave: () -> Void
    let onAppear: () -> Void

    var body: some View {
        Form {
            Section("任务") {
                TextField("要完成什么？", text: $draftTitle, axis: .vertical)
                    .lineLimit(2...4)
            }

            Section("优先级") {
                Picker("优先级", selection: $draftPriority) {
                    ForEach(TaskPriority.allCases) { priority in
                        Text(priority.title).tag(priority)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("截止日期") {
                Toggle("设置截止日期", isOn: $hasDueDate.animation())

                if hasDueDate {
                    DatePicker(
                        "截止时间",
                        selection: $draftDueDate,
                        displayedComponents: [.date, .hourAndMinute]
                    )

                    Button("清除日期", role: .destructive) {
                        hasDueDate = false
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(mode.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("取消") {
                    onCancel()
                }
            }

            ToolbarItem(placement: .confirmationAction) {
                Button(mode.confirmTitle) {
                    onSave()
                }
                .disabled(draftTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .onAppear {
            onAppear()
        }
    }
}

import SwiftUI

struct AddTaskBarView: View {
    let ctaGradient: [Color]
    let colorScheme: ColorScheme
    let action: () -> Void

    var body: some View {
        VStack {
            Button {
                action()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "plus")
                        .font(.headline.weight(.bold))

                    Text("添加新任务")
                        .font(.headline)

                    Spacer()
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: ctaGradient,
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 22, style: .continuous)
                )
                .shadow(color: colorScheme == .dark ? .black.opacity(0.3) : .black.opacity(0.16), radius: 16, y: 10)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 10)
        .background(.clear)
    }
}

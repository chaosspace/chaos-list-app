//
//  swiftTestApp.swift
//  swiftTest
//
//  Created by ByteDance on 2026/5/23.
//

import SwiftUI
import SwiftData

@main
struct swiftTestApp: App {
    @State private var showsSplash = true

    private let sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()

                if showsSplash {
                    SplashView()
                        .transition(.opacity.combined(with: .scale(scale: 1.008)))
                }
            }
            .task {
                guard showsSplash else { return }
                try? await Task.sleep(for: .seconds(1.32))
                withAnimation(.easeInOut(duration: 0.5)) {
                    showsSplash = false
                }
            }
        }
        .modelContainer(sharedModelContainer)
    }
}

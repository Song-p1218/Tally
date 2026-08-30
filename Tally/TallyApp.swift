//
//  TallyApp.swift
//  Tally
//
//  Created by 宋萍萍 on 2026/8/30.
//

import SwiftUI
import SwiftData

@main
struct TallyApp: App {
    private let modelContainer: ModelContainer = {
        let schema = Schema([LedgerTransaction.self, LedgerCategory.self])
        do {
            return try ModelContainer(for: schema)
        } catch {
            fatalError("无法创建本地数据库：\(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(modelContainer)
    }
}

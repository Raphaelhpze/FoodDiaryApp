//
//  FoodDiaryAppApp.swift
//  FoodDiaryApp
//
//  Created by AI Assistant on 2024-08-21.
//

import SwiftUI

@main
struct FoodDiaryAppApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}

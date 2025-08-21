//
//  ContentView.swift
//  FoodDiaryApp
//
//  Created by AI Assistant on 2024-08-21.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var ollamaService = OllamaService()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            AddFoodView()
                .tabItem {
                    Image(systemName: "plus.circle")
                    Text("添加食物")
                }
                .tag(0)
            
            FoodHistoryView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("历史记录")
                }
                .tag(1)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("设置")
                }
                .tag(2)
        }
        .environmentObject(ollamaService)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}

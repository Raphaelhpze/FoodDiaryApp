//
//  FoodHistoryView.swift
//  FoodDiaryApp
//
//  Created by AI Assistant on 2024-08-21.
//

import SwiftUI
import CoreData

struct FoodHistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \FoodEntry.timestamp, ascending: false)],
        animation: .default)
    private var foodEntries: FetchedResults<FoodEntry>
    
    @State private var selectedDate = Date()
    @State private var showingDatePicker = false
    
    var body: some View {
        NavigationView {
            VStack {
                // 日期选择器
                HStack {
                    Button(action: {
                        showingDatePicker.toggle()
                    }) {
                        HStack {
                            Image(systemName: "calendar")
                            Text(dateFormatter.string(from: selectedDate))
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(uiColor: .systemGray6))
                        .cornerRadius(8)
                    }
                    .foregroundColor(.primary)
                    
                    Spacer()
                    
                    // 今日总卡路里
                    VStack(alignment: .trailing) {
                        Text("今日总计")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(Int(todayTotalCalories)) 卡")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.orange)
                    }
                }
                .padding(.horizontal)
                
                if showingDatePicker {
                    DatePicker("选择日期", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(GraphicalDatePickerStyle())
                        .padding()
                        .background(Color(uiColor:.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal)
                        .transition(.opacity)
                }
                
                // 食物列表
                List {
                    ForEach(filteredEntries, id: \.id) { entry in
                        FoodEntryRow(entry: entry)
                    }
                    .onDelete(perform: deleteEntries)
                }
                .listStyle(PlainListStyle())
                
                if filteredEntries.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "tray")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                        Text("这一天还没有记录")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("去添加一些食物吧！")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle("食物日记")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
            .animation(.easeInOut, value: showingDatePicker)
        }
    }
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }
    
    private var filteredEntries: [FoodEntry] {
        let calendar = Calendar.current
        return foodEntries.filter { entry in
            guard let timestamp = entry.timestamp else { return false }
            return calendar.isDate(timestamp, inSameDayAs: selectedDate)
        }
    }
    
    private var todayTotalCalories: Double {
        let calendar = Calendar.current
        let today = Date()
        return foodEntries
            .filter { entry in
                guard let timestamp = entry.timestamp else { return false }
                return calendar.isDate(timestamp, inSameDayAs: today)
            }
            .reduce(0) { $0 + $1.calories }
    }
    
    private func deleteEntries(offsets: IndexSet) {
        withAnimation {
            offsets.map { filteredEntries[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                // 处理错误
                print("删除失败: \(error)")
            }
        }
    }
}

struct FoodEntryRow: View {
    let entry: FoodEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.name ?? "未知食物")
                        .font(.headline)
                        .fontWeight(.medium)
                    
                    Text(entry.foodDescription ?? "")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(Int(entry.calories)) 卡")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                    
                    if let timestamp = entry.timestamp {
                        Text(timeFormatter.string(from: timestamp))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            if let suggestion = entry.aiSuggestion, !suggestion.isEmpty {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                        .font(.caption)
                    Text(suggestion)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                .padding(.top, 4)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }
}

struct FoodHistoryView_Previews: PreviewProvider {
    static var previews: some View {
        FoodHistoryView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}

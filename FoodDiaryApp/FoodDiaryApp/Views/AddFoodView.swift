//
//  AddFoodView.swift
//  FoodDiaryApp
//
//  Created by AI Assistant on 2024-08-21.
//

import SwiftUI
import CoreData

struct AddFoodView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @EnvironmentObject var ollamaService: OllamaService
    
    @State private var foodDescription = ""
    @State private var isAnalyzing = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var analysisResult: (calories: Double, suggestion: String)?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("描述你吃的食物")
                    .font(.title2)
                    .fontWeight(.semibold)
                    .padding(.top)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("食物描述")
                        .font(.headline)
                    
                    TextEditor(text: $foodDescription)
                        .frame(minHeight: 100)
                        .padding(8)
                        .background(Color(uiColor:.systemGray6))
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color(uiColor:.systemGray4), lineWidth: 1)
                        )
                }
                .padding(.horizontal)
                
                if let result = analysisResult {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "flame.fill")
                                .foregroundColor(.orange)
                            Text("AI 分析结果")
                                .font(.headline)
                        }
                        
                        HStack {
                            Text("预估卡路里:")
                                .fontWeight(.medium)
                            Spacer()
                            Text("\(Int(result.calories)) 卡")
                                .fontWeight(.bold)
                                .foregroundColor(.orange)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("营养建议:")
                                .fontWeight(.medium)
                            Text(result.suggestion)
                                .font(.body)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding()
                    .background(Color(uiColor:.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                Spacer()
                
                VStack(spacing: 12) {
                    Button(action: analyzeFood) {
                        HStack {
                            if isAnalyzing {
                                ProgressView()
                                    .scaleEffect(0.8)
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "brain.head.profile")
                            }
                            Text(isAnalyzing ? "AI 分析中..." : "AI 分析食物")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(foodDescription.isEmpty ? Color.gray : Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(foodDescription.isEmpty || isAnalyzing)
                    
                    if analysisResult != nil {
                        Button(action: saveFoodEntry) {
                            HStack {
                                Image(systemName: "checkmark.circle")
                                Text("保存到日记")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("添加食物")
            .alert("提示", isPresented: $showAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func analyzeFood() {
        guard !foodDescription.isEmpty else { return }
        
        isAnalyzing = true
        
        Task {
            do {
                let result = try await ollamaService.analyzeFood(foodDescription: foodDescription)
                
                await MainActor.run {
                    self.analysisResult = result
                    self.isAnalyzing = false
                }
            } catch {
                await MainActor.run {
                    self.isAnalyzing = false
                    self.alertMessage = "AI 分析失败: \(error.localizedDescription)\n请确保 Ollama 服务正在运行。"
                    self.showAlert = true
                }
            }
        }
    }
    
    private func saveFoodEntry() {
        guard let result = analysisResult else { return }
        
        let newEntry = FoodEntry(context: viewContext)
        newEntry.id = UUID()
        newEntry.name = extractFoodName(from: foodDescription)
        newEntry.foodDescription = foodDescription
        newEntry.calories = result.calories
        newEntry.aiSuggestion = result.suggestion
        newEntry.timestamp = Date()
        
        do {
            try viewContext.save()
            
            // 清空表单
            foodDescription = ""
            analysisResult = nil
            
            alertMessage = "食物记录已保存！"
            showAlert = true
        } catch {
            alertMessage = "保存失败: \(error.localizedDescription)"
            showAlert = true
        }
    }
    
    private func extractFoodName(from foodDescription: String) -> String {
        // 简单提取食物名称的逻辑
        let words = foodDescription.components(separatedBy: .whitespaces)
        return words.first ?? "未知食物"
    }
}

struct AddFoodView_Previews: PreviewProvider {
    static var previews: some View {
        AddFoodView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
            .environmentObject(OllamaService())
    }
}

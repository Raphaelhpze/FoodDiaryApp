//
//  OllamaService.swift
//  FoodDiaryApp
//
//  Created by AI Assistant on 2024-08-21.
//

import Foundation

struct OllamaResponse: Codable {
    let response: String
    let done: Bool
}

struct OllamaRequest: Codable {
    let model: String
    let prompt: String
    let stream: Bool
}

class OllamaService: ObservableObject {
    private let baseURL = "http://localhost:11434"
    private let model = "qwen3:8b"
    
    func analyzeFood(foodDescription: String) async throws -> (calories: Double, suggestion: String) {
        let prompt = """
        请分析以下食物描述，并提供准确的卡路里估算和营养建议。请用中文回答，格式如下：
        
        食物：\(foodDescription)
        
        请按以下格式回答：
        卡路里：[数字]
        建议：[营养建议和健康提示]
        
        只返回卡路里数字和建议内容，不要其他解释。
        """
        
        let request = OllamaRequest(model: model, prompt: prompt, stream: false)
        
        guard let url = URL(string: "\(baseURL)/api/generate") else {
            throw URLError(.badURL)
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = try JSONEncoder().encode(request)
        
        let (data, _) = try await URLSession.shared.data(for: urlRequest)
        let response = try JSONDecoder().decode(OllamaResponse.self, from: data)
        
        return parseResponse(response.response)
    }
    
    private func parseResponse(_ response: String) -> (calories: Double, suggestion: String) {
        let lines = response.components(separatedBy: .newlines)
        var calories: Double = 0
        var suggestion = ""
        
        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespaces)
            if trimmedLine.hasPrefix("卡路里：") {
                let calorieString = trimmedLine.replacingOccurrences(of: "卡路里：", with: "")
                calories = Double(calorieString.trimmingCharacters(in: .whitespaces)) ?? 0
            } else if trimmedLine.hasPrefix("建议：") {
                suggestion = trimmedLine.replacingOccurrences(of: "建议：", with: "")
            }
        }
        
        // 如果解析失败，提供默认值
        if calories == 0 {
            calories = 100 // 默认卡路里
        }
        if suggestion.isEmpty {
            suggestion = "请注意均衡饮食，适量摄入各种营养素。"
        }
        
        return (calories: calories, suggestion: suggestion)
    }
    
    func testConnection() async -> Bool {
        guard let url = URL(string: "\(baseURL)/api/tags") else {
            return false
        }
        
        do {
            let (_, response) = try await URLSession.shared.data(from: url)
            if let httpResponse = response as? HTTPURLResponse {
                return httpResponse.statusCode == 200
            }
        } catch {
            print("Ollama连接测试失败: \(error)")
        }
        
        return false
    }
}

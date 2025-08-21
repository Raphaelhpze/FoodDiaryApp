//
//  SettingsView.swift
//  FoodDiaryApp
//
//  Created by AI Assistant on 2024-08-21.
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var ollamaService: OllamaService
    @State private var isTestingConnection = false
    @State private var connectionStatus: ConnectionStatus = .unknown
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    enum ConnectionStatus {
        case unknown, connected, disconnected
        
        var color: Color {
            switch self {
            case .unknown: return .gray
            case .connected: return .green
            case .disconnected: return .red
            }
        }
        
        var text: String {
            switch self {
            case .unknown: return "未知"
            case .connected: return "已连接"
            case .disconnected: return "未连接"
            }
        }
        
        var icon: String {
            switch self {
            case .unknown: return "questionmark.circle"
            case .connected: return "checkmark.circle.fill"
            case .disconnected: return "xmark.circle.fill"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                Section("AI 服务状态") {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Ollama 服务")
                                .font(.headline)
                            Text("本地 AI 模型服务")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 8) {
                            Image(systemName: connectionStatus.icon)
                                .foregroundColor(connectionStatus.color)
                            Text(connectionStatus.text)
                                .foregroundColor(connectionStatus.color)
                                .fontWeight(.medium)
                        }
                    }
                    
                    Button(action: testConnection) {
                        HStack {
                            if isTestingConnection {
                                ProgressView()
                                    .scaleEffect(0.8)
                            } else {
                                Image(systemName: "arrow.clockwise")
                            }
                            Text(isTestingConnection ? "测试中..." : "测试连接")
                        }
                    }
                    .disabled(isTestingConnection)
                }
                
                Section("模型信息") {
                    HStack {
                        Text("模型名称")
                        Spacer()
                        Text("Qwen3:8b")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("服务地址")
                        Spacer()
                        Text("localhost:11434")
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("使用说明") {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("设置步骤：")
                            .fontWeight(.medium)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("1. 安装 Ollama")
                            Text("   访问 https://ollama.com/download")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text("2. 下载模型")
                            Text("   在终端运行: ollama pull qwen3:8b")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text("3. 启动服务")
                            Text("   Ollama 会自动在后台运行")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section("关于") {
                    HStack {
                        Text("应用版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("开发者")
                        Spacer()
                        Text("AI Assistant")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("设置")
            .onAppear {
                testConnection()
            }
            .alert("连接测试", isPresented: $showAlert) {
                Button("确定", role: .cancel) { }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func testConnection() {
        isTestingConnection = true
        
        Task {
            let isConnected = await ollamaService.testConnection()
            
            await MainActor.run {
                self.connectionStatus = isConnected ? .connected : .disconnected
                self.isTestingConnection = false
                
                if isConnected {
                    self.alertMessage = "✅ Ollama 服务连接成功！\n模型可以正常使用。"
                } else {
                    self.alertMessage = "❌ 无法连接到 Ollama 服务\n\n请确保：\n• Ollama 已安装并运行\n• Qwen3:8b 模型已下载\n• 服务运行在 localhost:11434"
                }
                self.showAlert = true
            }
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(OllamaService())
    }
}

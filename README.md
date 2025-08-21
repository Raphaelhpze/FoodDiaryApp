# Food Diary App

一款基于SwiftUI的iOS食物日记应用，帮助用户记录每日饮食并获得AI分析建议。

## 功能特性

- 🍽️ **食物记录**：轻松添加和管理每日饮食记录
- 🧠 **AI智能分析**：集成本地Ollama AI服务，提供卡路里估算和营养建议
- 📊 **历史查看**：按日期查看历史记录和统计信息
- 📱 **现代化UI**：使用SwiftUI构建的响应式用户界面

## 技术栈

- SwiftUI - 用户界面开发
- CoreData - 本地数据持久化
- Ollama - 本地AI模型服务
- Swift - 后端逻辑实现

## 安装说明

### 系统要求

- iOS 17.0 或更高版本
- Xcode 15.0 或更高版本

### AI服务配置

1. 安装 [Ollama](https://ollama.com/download)
2. 在终端运行以下命令下载模型：
   ```bash
   ollama pull qwen3:8b
   ```
3. 启动Ollama服务（会自动在后台运行）

## 使用方法

1. 打开应用
2. 点击"添加食物"标签页
3. 输入食物描述
4. 点击"AI分析食物"按钮
5. 查看AI分析结果并保存记录
6. 在"历史记录"中查看所有记录

## 项目结构

```
FoodDiaryApp/
├── FoodDiaryApp/                 # 应用主目录
│   ├── Views/                    # UI视图文件
│   │   ├── ContentView.swift     # 主导航视图
│   │   ├── AddFoodView.swift     # 添加食物视图
│   │   ├── FoodHistoryView.swift # 食物历史记录视图
│   │   └── SettingsView.swift    # 设置视图
│   ├── Services/                 # 服务文件
│   │   └── OllamaService.swift   # AI服务实现
│   ├── Persistence.swift         # 数据持久化控制器
│   ├── FoodEntry+CoreDataClass.swift # CoreData实体类
│   └── FoodEntry+CoreDataProperties.swift # CoreData实体属性
├── FoodDiary.xcdatamodeld/       # 数据模型文件
└── FoodDiaryApp.xcodeproj/       # Xcode项目文件
```

## 开发贡献

欢迎提交issue和pull request来改进这个项目。

## 许可证

本项目仅供学习使用。

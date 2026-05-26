# DefaultOpenManager

一个 macOS SwiftUI App，用于管理各个文件后缀的默认打开方式。

## 已实现功能

- 扫描当前用户 `~` 下出现过的所有文件后缀，并排除 `~/Library`
- 使用 LaunchServices 读取每个后缀当前的默认打开 App
- SwiftUI 列表展示：左侧文件后缀，右侧当前 App 名称和 bundle identifier 右对齐，App 图标置于最右侧
- 默认只显示已有默认打开方式的后缀；没有打开方式的后缀默认折叠
- 新增“按 App”视图：展示所有声明可打开文件的 App
- 点击某 App 后显示它能打开的所有文件类型，左侧文件类型，右侧当前打开方式
- App 详情中的文件类型同样可以点击并修改默认打开方式
- 将文件类型列表抽成 `FileAssociationListView`，供“按文件类型”和“按 App 详情”复用
- 点击列表单元后弹窗展示可打开该后缀的所有 App
- 点击 App 后通过 `LSSetDefaultRoleHandlerForContentType` 设置并保存默认打开方式
- 将当前默认打开方式导出为 JSON
- 从 JSON 恢复默认打开方式
- 提供工具函数：
  - `Utils/getAllAppsWithExt.swift`
  - `Utils/getAppWithExt.swift`
  - `Utils/getAllExtsWithApp.swift`
  - `Utils/getAllApp.swift`
  - `Utils/getAllExts.swift`
  - `Utils/getIcon.swift`
  - `Storage/storeConfig.swift`
  - `Storage/restoreConfig.swift`

## 运行方式

1. 用 Xcode 打开 `DefaultOpenManager.xcodeproj`
2. 选择 `DefaultOpenManager` Scheme
3. Build & Run

- 优化窗口缩小时的文本布局，长 App 名称、bundle identifier 和路径会自动截断，不再越界
- App 列表和 App 选择列表均支持整行点击

## 注意事项

- 推荐 macOS 13.0 或更高版本。
- 工程默认未启用 App Sandbox，因为需要扫描用户主目录并调用 LaunchServices 修改系统默认打开方式。
- 恢复 JSON 会真实修改系统文件关联，请确认配置来源可信。
- 首次扫描用户主目录可能需要一些时间，取决于文件数量。

# Tally 工程协作指南

## 项目概况

Tally 是一个使用 SwiftUI 构建的 iOS / iPadOS 应用。当前工程处于初始化阶段，仅包含 Xcode 模板代码；产品基线见 `Docs/PRODUCT_SPEC.md`。

- 工程：`Tally.xcodeproj`
- Scheme / Target：`Tally`
- Bundle ID：`edu.njust.ptsd.Tally`
- 最低系统版本：iOS 26.5
- Swift 语言版本：Swift 5
- 支持设备：iPhone、iPad
- 依赖：当前无第三方依赖

## 开始工作前

1. 阅读 `Docs/INDEX.md` 和所涉及的规格文档。
2. 运行 `git status --short`，保留用户已有且与任务无关的修改。
3. 使用 `xcodebuild -list -project Tally.xcodeproj` 确认 Scheme 未发生意外变化。

## 实现约束

- 优先使用 SwiftUI 和 Apple 平台原生框架；引入第三方依赖前先说明必要性。
- 保持 `TallyApp` 仅负责应用入口和顶层依赖装配，避免在其中放置业务逻辑。
- 新功能按职责拆分为小型 View、模型和服务；不要让 `ContentView` 演变成集中式大文件。
- UI 状态更新必须在主 actor 上进行；长耗时和 I/O 工作不得阻塞主线程。
- 用户可见文本应为后续本地化留出空间，不在多处复制相同字符串。
- 不擅自提高最低系统版本、修改 Bundle ID、签名团队或版本号。
- 产品行为有变化时，同步更新 `Docs/PRODUCT_SPEC.md` 或新增并索引相应文档。

## 验证要求

- 文档或工程元数据变更：至少检查 `git diff --check`。
- Swift 代码变更：执行一次干净 Debug 构建。
- 若引入可测试的业务逻辑，应同时增加单元测试；当前工程尚无测试 Target，新增前先在任务范围内明确。
- 不以删除断言、忽略编译错误或放宽警告规则的方式让验证通过。

推荐的无签名构建命令：

```sh
xcodebuild \
  -project Tally.xcodeproj \
  -scheme Tally \
  -configuration Debug \
  -destination 'generic/platform=iOS' \
  -derivedDataPath DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  clean build
```

## Git 约定

- 不提交 `DerivedData`、用户级 Xcode 状态或构建产物。
- 提交应聚焦单一目的；除非任务明确要求，不创建提交、不重写历史。
- 提交前检查 `git status`、`git diff` 和验证结果，避免纳入无关文件。


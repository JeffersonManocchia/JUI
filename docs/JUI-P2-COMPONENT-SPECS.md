# JUI P2 组件规范 v1.0

> 技术基线：uni-app x 蒸汽模式（Vapor-only），HBuilderX 5.25+，Vue3 组合式 API。
> 继承 `docs/JUI-P0-COMPONENT-SPECS.md` 第 0 节的 12 条通用契约与 `docs/JUI-MOTION-SPEC.md` 动效 v2「利落落位」。
> P2 定位：**命令式 API 组件**——调用时不写模板标签，函数式触发。

---

## 0. 范围界定（重要）

按阶段 1 规划，P2 原含「原生依赖 / 命令式 API」两类。经阶段 2 拍板：

- **纳入核心包**：命令式 API 组件 `toast` / `notify` / `modal`——纯 uvue 可实现，五端一致。
- **不纳入核心包**：二维码、条形码、签名板等需 UTS / 原生 SDK 的能力。理由：Web / 小程序不支持 `native-view`，Android / iOS 需自定义基座，会破坏「纯 uvue、方便使用」的目标。后续以独立 companion 插件（如 `jui-native-qrcode`）按需提供。

因此 **P2 = 命令式三件套 + 一个宿主组件**，共 1 个组件目录 + 3 组 API。

---

## 1. 架构：命令式 API 如何工作

uni-app x 蒸汽模式不支持 `app.config.globalProperties`，且无法在 JS 中动态创建组件。因此采用业内成熟方案（函数式调用 + 全局挂载一次宿主）：

```
业务代码                        模块级 store                     宿主组件（挂载一次）
jui.showToast(...)  ──写──▶  reactive state  ──响应式驱动──▶  <j-feedback-host />
                                  ▲
jui.hideToast()     ──写──────────┘
```

1. **`composables/jui-feedback.uts`**：模块级 `reactive` 单例（三份状态：toast / notify / modal）+ 命令式函数。state 必须定义在模块级（非函数内），保证全 App 单例。
2. **`<j-feedback-host />`**：在常驻根布局挂载**一次**，读取 store 的响应式状态渲染三类浮层。App.uvue 通常不渲染 template，应挂在自定义根布局 / Tab 根页 / 常驻壳页。
3. **命令式函数**：业务页面 `import { jui } from '@/uni_modules/jui'` 后直接调 `jui.showToast(...)`，无需页面内写 DOM。

### UTS 三条硬约束（经验证）

- `reactive` state 放模块级；放函数内会每次新建、不再是单例。
- `function` 声明不能作为值传递；对外暴露用箭头函数包装（`showToast: (o) => doShowToast(o)`）。
- 宿主组件卸载时清理所有 timer，避免浮层状态残留。

---

## 2. API 总览

| API | 用途 | 定位 | 自动关闭 | DOM 预算 |
|---|---|---|---|---|
| `jui.showToast(options)` / `jui.hideToast()` | 轻提示 | 居中 / 上 / 下 | 是（duration） | 2–3 |
| `jui.showNotify(options)` / `jui.hideNotify()` | 顶部通知条 | 顶部通栏 | 是（duration） | 2–3 |
| `jui.showModal(options)` | 模态对话框 | 居中 | 否（需操作） | 2+n |

> 三个 API 共用 `<j-feedback-host />`，宿主内部按 `state.active` 决定渲染哪一个；同一时刻只显示一个浮层，避免叠加。

---

## 3. `jui.showToast(options)`

| 字段 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `type` | `'default' \| 'success' \| 'error' \| 'warning' \| 'loading'` | `'default'` | 语义类型，决定图标与配色 |
| `message` | `string` | `''` | 提示文案（业务传入，库内无中文） |
| `duration` | `number` | `2000` | 毫秒；`0` 表示不自动关闭 |
| `position` | `'center' \| 'top' \| 'bottom'` | `'center'` | 垂直位置 |
| `mask` | `boolean` | `false` | 是否显示透明蒙层（防穿透点击） |

- `jui.hideToast()` 立即关闭并清理 timer。
- `loading` 类型需业务自行 `hideToast()`，不自动关闭（duration 默认对 loading 无效）。
- 动效：进入 opacity + 4px 位移淡入（v2 揭示型 200ms），退出纯 opacity 140ms，无超调。

---

## 4. `jui.showNotify(options)`

| 字段 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `type` | `'info' \| 'success' \| 'warning' \| 'error'` | `'info'` | 语义类型 |
| `message` | `string` | `''` | 通知文案 |
| `duration` | `number` | `2500` | 毫秒；`0` 不自动关闭 |
| `closable` | `boolean` | `false` | 是否显示关闭按钮 |

- 顶部通栏，从上方单向滑入 240ms（v2 reveal），退出单向滑出。
- `jui.hideNotify()` 关闭。
- 点击事件通过 options 内的 `onClick?: () => void` 回调；回调须用箭头函数传入（UTS 约束）。

---

## 5. `jui.showModal(options)`

| 字段 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `title` | `string` | `''` | 标题 |
| `content` | `string` | `''` | 正文 |
| `showCancel` | `boolean` | `true` | 是否显示取消按钮 |
| `confirmText` | `string` | `''` | 确认按钮文案（业务传入） |
| `cancelText` | `string` | `''` | 取消按钮文案（业务传入） |

| 回调 | 类型 | 说明 |
|---|---|---|
| `onConfirm` | `() => void` | 点击确认后调用，随后自动关闭 |
| `onCancel` | `() => void` | 点击取消后调用，随后自动关闭 |

- 不自动关闭；必须点击按钮触发回调后关闭。点击遮罩不关闭（防误触）。
- 动效：遮罩 opacity 淡入 + 面板 translateY 单向滑入 240ms（v2 reveal），退出单向滑出，播完再移节点。
- `jui.hideModal()` 可强制关闭（不触发回调）。

---

## 6. `<j-feedback-host />` 宿主组件

- 全 App 挂载一次；无 props、无 slots、无 events。
- 单根节点容器，内部按 store 状态条件渲染 toast / notify / modal 三个分支，同一时刻至多一个可见。
- 所有文案由 API options 传入，组件内零中文硬编码。
- 卸载时清理所有 timer 与回调引用。
- 三档 motion 遵循全局 `motion` 配置（full / reduced / none）。

---

## 7. 分批策略

| 批次 | 内容 | 分支 |
|---|---|---|
| batch1 | store 基础设施 + `<j-feedback-host />` + toast / notify | `feat/p2-batch1` |
| batch2 | modal + store 扩展 + 文档收尾 | `feat/p2-batch2` |
| 汇总 | 合并为 `p2` 分支（不合并 main） | `p2` |

---

## 8. 验收清单

- [ ] `import { jui } from '@/uni_modules/jui'` 可直接调用三个 show 方法。
- [ ] 常驻根布局挂一次 `<j-feedback-host />` 后，任意页面均可触发浮层。
- [ ] toast / notify 到时长自动关闭，timer 清理干净。
- [ ] modal 必须由按钮关闭，遮罩点击不关闭。
- [ ] 三类浮层同一时刻只显示一个。
- [ ] 动效单向无超调，符合 v2 语言。
- [ ] 组件内零中文硬编码，文案全部来自 options。
- [ ] H5 编译通过（CLI `launch web --compile`）。

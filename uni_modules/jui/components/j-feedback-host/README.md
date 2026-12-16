# j-feedback-host 命令式浮层宿主

> P2 batch1 · 命令式 API 的渲染宿主。全局挂载一次，配合 `jui.showToast / showNotify / showModal` 使用。

## 为什么需要它

uni-app x 蒸汽模式不支持 `app.config.globalProperties`，也无法在 JS 中动态创建组件。JUI 采用「模块级 reactive store + 全局挂载一次宿主」方案：业务页面只调函数、不写浮层 DOM。

宿主必须挂在**真正常驻的根布局**（自定义根布局 / Tab 根页 / 常驻壳页）。App.uvue 通常不渲染 template，挂在那里无效。上一页的宿主不会盖到当前页，因此不要指望挂在页面栈底层页。

## 使用

### 1. 挂载宿主（全 App 一次）

```vue
<!-- 在常驻根布局中 -->
<j-feedback-host />
```

easycom 自动引入，无需 import。

### 2. 调用 API

```ts
import { jui } from '@/uni_modules/jui'

// 轻提示
jui.showToast({ type: 'success', message: 'Saved', duration: 2000 })
jui.showToast({ type: 'loading', message: 'Loading...', mask: true }) // 需手动 hideToast
jui.hideToast()

// 顶部通知
jui.showNotify({
  type: 'warning',
  message: 'Network unavailable',
  closable: true,
  onClick: () => { /* ... */ }   // 回调须为箭头函数
})
jui.hideNotify()

// 模态框（不自动关闭，靠按钮回调）
jui.showModal({
  title: 'Confirm',
  content: 'Delete this item?',
  confirmText: 'Delete',
  cancelText: 'Cancel',
  onConfirm: () => { /* ... */ },
  onCancel: () => { /* ... */ }
})
jui.hideModal()   // 强制关闭，不触发回调

// 关闭当前任意浮层
jui.hideAll()
```

## showToast options

| 字段 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `type` | `'default'\|'success'\|'error'\|'warning'\|'loading'` | `'default'` | 语义类型 |
| `message` | `string` | `''` | 文案 |
| `duration` | `number` | `2000` | 毫秒；`0` 不自动关闭；`loading` 类型忽略此项 |
| `position` | `'center'\|'top'\|'bottom'` | `'center'` | 垂直位置 |
| `mask` | `boolean` | `false` | 透明蒙层，防穿透点击 |

## showNotify options

| 字段 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `type` | `'info'\|'success'\|'warning'\|'error'` | `'info'` | 语义类型 |
| `message` | `string` | `''` | 文案 |
| `duration` | `number` | `2500` | 毫秒；`0` 不自动关闭 |
| `closable` | `boolean` | `false` | 显示关闭按钮 |
| `onClick` | `() => void` | — | 点击回调（箭头函数） |

## showModal options

| 字段 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `title` | `string` | `''` | 标题 |
| `content` | `string` | `''` | 正文 |
| `showCancel` | `boolean` | `true` | 显示取消按钮 |
| `confirmText` | `string` | `'OK'` | 确认按钮文案 |
| `cancelText` | `string` | `'Cancel'` | 取消按钮文案 |
| `onConfirm` | `() => void` | — | 确认回调 |
| `onCancel` | `() => void` | — | 取消回调 |

## 行为约定

- 三类浮层**互斥**：同一时刻只显示一个，新的 show 会替换旧的并重置 timer。
- `toast` / `notify` 到 `duration` 自动关闭并清理 timer；`modal` 不自动关闭。
- 点击 `modal` 遮罩**不关闭**（防误触）；必须点按钮或调 `hideModal()`。
- 确认 / 取消回调执行前先关闭浮层；回调须为箭头函数（UTS「函数声明不能作为值传递」约束）。

## 动效（v2 利落落位）

- toast：opacity + 4px 位移淡入 140ms，无超调。
- notify：从顶部单向滑入 240ms（EASE_DECELERATE），退出单向。
- modal：遮罩 opacity 淡入 200ms + 面板 translateY 单向滑入 240ms。
- 三档 motion：`reduced` 仅 opacity；`none` 立即显示。

## externalClass

`jui-feedback-toast` / `jui-feedback-toast-icon` / `jui-feedback-toast-msg` / `jui-feedback-toast-spinner` / `jui-feedback-notify` / `jui-feedback-notify-msg` / `jui-feedback-notify-close` / `jui-feedback-modal` / `jui-feedback-modal-title` / `jui-feedback-modal-content` / `jui-feedback-modal-actions` / `jui-feedback-modal-btn-cancel` / `jui-feedback-modal-btn-confirm`

## DOM 预算

单实例：toast 2–3 / notify 2–3 / modal 4+n。宿主自身 1 节点常驻。

## 实现要点

- module-level `reactive` state（单例），回调存普通模块变量（不放进 state）。
- 回调与 timer 在 hide / 卸载时清理；`onUnmounted` 调 `hideToast()`。
- 文案全部来自 options，组件内零中文硬编码。
- 位置用 flex 布局，不使用百分比 `max-width` / `translateX(%)`（uni-app x 不支持）。

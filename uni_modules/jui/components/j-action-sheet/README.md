# j-action-sheet 操作面板

底部弹出的操作面板，含遮罩、标题、操作项与取消项。

## 用法

```vue
<j-action-sheet
  v-model:show="show"
  :actions="actions"
  title="选择操作"
  cancel-text="取消"
  @select="onSelect"
/>
```

```ts
const actions = [{ text: '编辑' }, { text: '删除', disabled: true }]
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `show` | `boolean` | `false` | 显隐，`v-model:show` |
| `actions` | `SheetAction[]` | 必填 | `{ text, disabled? }` |
| `title` | `string` | `''` | 标题，空则不渲染 |
| `cancelText` | `string` | `''` | 取消按钮文案，由业务提供 |

## Events

| 名称 | 载荷 | 说明 |
|---|---|---|
| `update:show` | `boolean` | 请求关闭时发出 false |
| `select` | `{ action, index }` | 选中某项（disabled 项不触发） |
| `cancel` | — | 点击取消 |
| `close` | — | 退出动画结束后触发（240ms） |

## externalClass

`jui-action-sheet` / `jui-action-sheet-mask` / `jui-action-sheet-panel` / `jui-action-sheet-title` / `jui-action-sheet-item` / `jui-action-sheet-item-text` / `jui-action-sheet-cancel`

## CSS 变量

`--jui-color-surface`、`--jui-color-border`、`--jui-color-text`、`--jui-color-text-secondary`、`--jui-radius-lg`

## DOM 预算

2 + 2n（遮罩 + 面板 + 每项容器/text，标题/取消按需）。

## 动效

- 进入：遮罩 `opacity 0→1` + 面板 `translateY(100%→0)` 单向滑入 240ms。
- 退出：反向单向，动画结束才移除节点。
- 曲线 `--jui-ease-decelerate`，`motion=none` 时瞬时切换。
- 文本全部由 props 传入，组件内无中文硬编码。

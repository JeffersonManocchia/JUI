# j-skeleton

骨架屏。`loading` 为 true 时显示占位块，false 时通过默认插槽渲染真实内容。微光为单一循环动画，1200ms 缓动，低对比度，不做高亮扫光的强装饰效果。

## 用法

```html
<j-skeleton :loading="loading" :rows="3" avatar>
  <text>真实内容</text>
</j-skeleton>
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| loading | boolean | `true` | 为 false 时渲染默认插槽 |
| rows | number | `3` | 占位行数；末行固定为 60% 宽度 |
| avatar | boolean | `false` | 是否显示圆形头像占位 |
| animate | boolean | `true` | 是否启用微光；关闭后无动画对象 |

## Events / Methods

无。

## Slots

`default`：`loading === false` 时渲染的真实内容。

## externalClass

`jui-skeleton-avatar`、`jui-skeleton-line`、`jui-skeleton-block`。

## CSS 变量

`--jui-skeleton-base`、`--jui-skeleton-sheen`、`--jui-radius-sm/pill`、`--jui-space-2/3`。

## 实现要点

- DOM 预算 2+n（头像可选 + n 行 + 微光层）。
- 微光通过 `motion.uts` 的 `shimmer()` 在 `UniElement` 上执行，经 Vue 响应式的部分只有 prop。
- 单个实例只有一个定时器/动画对象；卸载或 `animate` 变 false 时 `cancel()`。
- 动效档位为 `none` 时不创建动画；列表场景循环动画建议不超过 2 个。
- 微光层**不加 `flatten`**。

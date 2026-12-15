# j-divider

分割线。支持水平/垂直方向；水平态可带居中文字。无交互、无动画。

## 用法

```html
<j-divider text="或" />
<j-divider direction="vertical" />
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| direction | `'horizontal' \| 'vertical'` | `'horizontal'` | 方向 |
| text | string | `''` | 水平分割线的居中文字 |
| dashed | boolean | `false` | 预留属性，当前版本**未生效**（始终为实线） |

## Slots

`default`：水平态替代 `text` 的自定义内容；垂直态作为分割线内容容器。

## Events / Methods

无。

## externalClass

`jui-divider-line`、`jui-divider-text`。

## CSS 变量

`--jui-divider-color`、`--jui-color-text-tertiary`、`--jui-font-size-xs`、`--jui-space-3`。

## 实现要点

- DOM 预算 1–3 节点：纯线条 1，带文字 3。
- 垂直线用 `align-self: stretch` 撑满父容器高度，需父容器有明确高度。
- 文字写在 `text` 上，不依赖样式继承。

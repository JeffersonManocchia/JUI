# j-empty

空状态占位。含插图区、文案区、操作区三段。无交互逻辑、无动画。

## 用法

```html
<j-empty description="暂无数据">
  <template #icon><image src="/static/empty.png" /></template>
  <template #footer><text>去创建</text></template>
</j-empty>
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| description | string | `''` | 文案；为空且无默认插槽时不渲染文案节点 |
| image | string | `''` | 插图地址；为空时渲染内置几何占位图 |

## Slots

| 名称 | 说明 |
|---|---|
| default | 替换描述文案 |
| icon | 替换插图区 |
| footer | 底部操作区，存在时才渲染 |

## Events / Methods

无。

## externalClass

`jui-empty-icon`、`jui-empty-description`、`jui-empty-footer`。根节点可直接透传 `class` / `style`。

## CSS 变量

`--jui-empty-icon-color`、`--jui-color-surface`、`--jui-color-text-tertiary`、`--jui-space-4/5`、`--jui-radius-lg/xs`。

## 实现要点

- DOM 预算 3–4 节点。
- 内置占位图为两个 `view` 叠加的几何图形，不依赖图片资源。
- 文案写在 `text` 上；组件内无中文硬编码，描述完全由调用方提供。

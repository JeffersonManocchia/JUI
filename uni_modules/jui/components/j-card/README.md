# j-card

通用卡片容器。由 header / body / footer 三段组成，各段按需渲染。无交互、无动画。

## 用法

```html
<j-card title="订单概览" subtitle="今日 12 笔">
  <text>卡片正文</text>
  <template #extra><text>更多</text></template>
  <template #footer><text>底部操作</text></template>
</j-card>
```

`header`、`extra`、`footer` 插槽存在时才渲染对应节点；不传插槽时只有 body 一个节点。

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| title | string | `''` | 标题，有值时渲染 header |
| subtitle | string | `''` | 副标题，有值时渲染 header |
| bordered | boolean | `true` | 是否显示 1px 描边 |

## Slots

| 名称 | 说明 |
|---|---|
| default | 卡片正文 |
| header | 替换整个头部；存在时不渲染 title/subtitle |
| extra | 头部右侧区域 |
| footer | 底部区域 |

## Events / Methods

无。

## externalClass

`jui-card-header`、`jui-card-title`、`jui-card-subtitle`、`jui-card-body`、`jui-card-footer`。以 kebab-case 写在组件标签上，例如 `jui-card-header="my-header"`。根节点可直接透传 `class` / `style`。

## CSS 变量

`--jui-card-bg`、`--jui-card-border`、`--jui-radius-lg`、`--jui-space-4`、`--jui-space-3`、`--jui-font-size-lg/sm`、`--jui-font-weight-semibold`。

## 实现要点

- 单根节点 `view`，DOM 预算 2–7 节点。
- 标题与副标题写在 `text` 上并显式声明字体样式，不依赖继承。
- 不写死中文文案；文案由调用方通过 prop/slot 提供。

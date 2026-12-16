# j-grid 宫格

宫格布局，替代 `uni-grid`。数据驱动，内部用基础节点 `v-for` 生成，不创建子组件。

## 用法

```vue
<j-grid :columns="3" :gutter="8" :items="items" @itemClick="onItem" />
```

```ts
const items = [
  { text: '付款', icon: '/static/pay.png', value: 'pay' },
  { text: '收款' }
]
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `items` | `GridItem[]` | 必填 | `{ text, icon?, value? }` |
| `columns` | `number` | `3` | 列数，宽度按 `100% / columns` 均分 |
| `gutter` | `number` | `0` | 格子间距 px，实际为每项 `padding: gutter/2` |
| `border` | `boolean` | `false` | 每项是否显示 1px 描边 |

## Events

| 名称 | 载荷 | 说明 |
|---|---|---|
| `itemClick` | `{ item, index }` | 点击某一格 |

## Slots

| 名称 | 作用域参数 | 说明 |
|---|---|---|
| `item` | `{ item, index }` | 自定义每格内容，覆盖默认图标+文字 |

## externalClass

`jui-grid` / `jui-grid-item` / `jui-grid-icon` / `jui-grid-label`

## CSS 变量

`--jui-color-border`、`--jui-color-text`、`--jui-space-2/3`

## DOM 预算

1（根）+ 3n（每项：容器 + image/text×1~2）。

## 说明

纯布局无动效。图片仅作展示，不走原生能力。需要复杂 item 时用 `item` slot。

# j-steps

步骤条。支持水平与垂直排布；每项状态可由 `status` 单独覆盖，否则按 `current` 推导。完成态靠底色/描边颜色过渡（200ms），不做圆点放大或缩放回弹。

## 用法

```html
<j-steps
  :items="[
    { title: '下单', description: '已支付' },
    { title: '发货', description: '运输中' },
    { title: '收货', status: 'wait' }
  ]"
  :current="1"
  @item-click="onStepClick"
/>
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| items | `StepItem[]` | 必填 | `{ title, description?, status? }` |
| current | number | `0` | 当前步骤索引；`status` 未提供时由此推导 |
| direction | `'horizontal' \| 'vertical'` | `'horizontal'` | 排布方向 |

`status` 取值：`wait` / `process` / `finish` / `error`。

## Events

| 事件 | 载荷 | 说明 |
|---|---|---|
| itemClick | `{ index, item }` | 点击任一步骤；组件不改状态 |

## Slots

无。文案由 `items[].title` / `description` 提供。

## Methods

无。

## externalClass

`jui-steps-item`、`jui-steps-dot`、`jui-steps-line`、`jui-steps-title`、`jui-steps-description`。

## CSS 变量

`--jui-color-success`、`--jui-color-danger`、`--jui-color-primary`、`--jui-color-primary-bg`、`--jui-color-border`、`--jui-duration-base`、`--jui-ease-standard`。

## 实现要点

- DOM 预算 2+n（每项含圆点、文字，末项无连线）。
- 水平态连线用绝对定位 + `calc(50%)`；垂直态连线为 2×28px 竖条。
- 状态切换仅过渡 `background-color` / `border-color`，符合「利落落位」语言。
- 文字统一写在 `text` 上，样式不依赖父级继承。

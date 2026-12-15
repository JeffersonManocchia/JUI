# j-tabs

标签页。提供下划线（line）与胶囊（pill）两种形态，支持横向滚动与禁用项。下划线指示器为单段滑移 200ms，无 scaleX 回弹、无超调。

## 用法

```html
<j-tabs
  :items="tabs"
  v-model="active"
  variant="line"
  @change="onChange"
/>
```

```ts
const tabs = [
  { label: '推荐', value: 'rec' },
  { label: '关注', value: 'follow' },
  { label: '我的', value: 'mine', disabled: true }
] as { label: string, value: string, disabled?: boolean }[]
const active = ref<string>('rec')
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| items | `TabItem[]` | 必填 | `{ label, value, disabled? }` |
| modelValue | string \| number | `''` | 当前值，配合 `v-model` |
| variant | `'line' \| 'pill'` | `'line'` | 下划线 / 胶囊 |
| scrollable | boolean | `false` | 为 true 时用 `scroll-view` 横向滚动 |

## Events

| 事件 | 载荷 | 说明 |
|---|---|---|
| update:modelValue | string \| number | 供 `v-model` |
| change | `{ value, index, item }` | 选中项变化；禁用项不触发 |

## Slots

无。标签文案由 `items[].label` 提供。

## Methods（defineExpose）

| 方法 | 说明 |
|---|---|
| scrollTo(value) | 将指示器定位到指定 value，不触发事件、不做动画 |

## externalClass

`jui-tabs-list`、`jui-tabs-item`、`jui-tabs-label`、`jui-tabs-indicator`。

## CSS 变量

`--jui-tabs-track-color`、`--jui-tabs-indicator-color`、`--jui-color-primary`、`--jui-color-primary-bg`、`--jui-color-surface-muted`、`--jui-duration-base`。

## 实现要点

- DOM 预算 2+n（容器 + n 个 tab + 1 个指示器；pill 态无指示器）。
- 指示器初始宽度 1px，通过 `translateX(x) scaleX(w)` 定位，避免改 `width`。
- 位置测量：非微信小程序用 `getBoundingClientRect()`；微信小程序用 `getBoundingClientRectAsync()` 条件编译。
- 动效由 `motion.uts` 的 `animateIndicator()` 驱动，落位后 `fill: forwards`，无回弹。
- 动画元素**不加 `flatten`**（鸿蒙 Vapor 下拍平元素不支持动画）。

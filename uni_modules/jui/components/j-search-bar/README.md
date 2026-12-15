# j-search-bar

搜索输入框。支持 v-model、搜索确认、清除、焦点事件与四个插槽位。焦点态只做底色与描边过渡（140ms），无位移、无缩放。

## 用法

```html
<j-search-bar
  v-model="keyword"
  placeholder="搜索订单"
  clearable
  @search="onSearch"
/>
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| modelValue | string | `''` | 输入值，配合 `v-model` 使用 |
| placeholder | string | `''` | 占位文案 |
| disabled | boolean | `false` | 禁用输入与清除 |
| clearable | boolean | `true` | 有值时显示清除按钮 |
| maxlength | number | `140` | 最大输入长度 |
| confirmType | string | `'search'` | 传给内置 `input` 的 confirm-type |

## Events

| 事件 | 载荷 | 说明 |
|---|---|---|
| update:modelValue | string | 输入变化，供 `v-model` 使用 |
| change | string | 输入或清除后的值 |
| search | string | 点击确认/搜索键，`event.detail.value` |
| clear | — | 点击清除按钮 |
| focus / blur | — | 输入框聚焦 / 失焦 |

## Slots

`prefix`（替换放大镜）、`suffix`（输入框后）、`action`（最右侧操作区，如搜索按钮）。

## Methods（defineExpose）

| 方法 | 说明 |
|---|---|
| focus() | 聚焦输入框 |
| blur() | 失焦 |
| clear() | 清空并触发 `update:modelValue` / `change` / `clear` |

## externalClass

`jui-search-root`、`jui-search-icon`、`jui-search-input`、`jui-search-placeholder`、`jui-search-action`。

## CSS 变量

`--jui-search-bg`、`--jui-color-primary-border`、`--jui-color-surface`、`--jui-size-xl`、`--jui-radius-pill`、`--jui-duration-fast`、`--jui-ease-standard`。

## 实现要点

- DOM 预算 5–7 节点（含清除按钮与插槽）。
- 焦点反馈为 `background-color` + `border-color` 过渡，**不做 1px 上浮**。
- 清除按钮按压态 `scale(0.98)` 状态跟随，无自动回弹。
- 基线要求 HBuilderX 5.25+：`input` 的 class 使用 CSS 变量需该版本支持。
- 卸载无定时器，输入框 ref 由框架回收。

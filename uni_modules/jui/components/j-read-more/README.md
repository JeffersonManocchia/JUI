# j-read-more

长文本展开/收起。折叠高度按 `maxLines × 20px` 计算，展开用 `max-height` 过渡 200ms 减速曲线。按钮文案由调用方提供，组件内无中文硬编码。

## 用法

```html
<j-read-more
  :content="longText"
  :max-lines="3"
  expand-text="展开"
  collapse-text="收起"
  v-model="expanded"
  @change="onChange"
/>
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| content | string | `''` | 默认插槽未使用时的文本内容 |
| maxLines | number | `3` | 折叠时显示行数，行高固定 20px |
| expandText | string | `''` | 展开按钮文案；为空且有展开需求时请传插槽 |
| collapseText | string | `''` | 收起按钮文案 |
| modelValue | boolean | `false` | 是否展开，配合 `v-model` |

## Events

| 事件 | 载荷 | 说明 |
|---|---|---|
| update:modelValue | boolean | 供 `v-model` |
| change | boolean | 展开状态变化 |

## Slots

| 名称 | 说明 |
|---|---|
| default | 自定义内容，替代 `content` |
| action | 自定义操作区，替代默认展开/收起文字 |

## Methods

无。

## externalClass

`jui-read-more-content`、`jui-read-more-action`。

## CSS 变量

`--jui-color-primary`、`--jui-font-size-md`、`--jui-line-height-md`、`--jui-duration-base`。

## 实现要点

- DOM 预算 2–4 节点（内容 + 操作容器 + 文字）。
- 折叠高度由内联 `max-height` 控制，展开后设为 `none`，过渡只发生一次。
- 操作按钮点击区包含换行，视觉文字与点击热区分离；无按压回弹。
- 若内容中有富文本/图片，需自行调整 `maxLines` 对应的行高假设。

# j-drop-down 下拉筛选

单列下拉筛选器，点击触发面板展开，选中后回传值并收起。

## 用法

```vue
<j-drop-down
  v-model="filter"
  :options="options"
  label="全部"
  @change="onChange"
/>
```

```ts
const options = [
  { label: '全部', value: 'all' },
  { label: '销量', value: 'sales' }
]
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `modelValue` | `string \| number \| null` | `null` | 当前值，`v-model` |
| `options` | `DropOption[]` | 必填 | `{ label, value }` |
| `label` | `string` | `''` | 未选中时显示的占位文案 |
| `multiple` | `boolean` | `false` | 预留字段，当前单列单选 |

## Events

| 名称 | 载荷 | 说明 |
|---|---|---|
| `update:modelValue` | `value` | 选中变化 |
| `change` | `value` | 选中变化 |
| `open` | — | 面板展开 |
| `close` | — | 面板收起动画结束 |

## externalClass

`jui-drop-down` / `jui-drop-down-trigger` / `jui-drop-down-label` / `jui-drop-down-arrow` / `jui-drop-down-panel` / `jui-drop-down-option` / `jui-drop-down-option-text`

## CSS 变量

`--jui-color-surface`、`--jui-color-surface-muted`、`--jui-color-border`、`--jui-color-primary`、`--jui-ease-decelerate`

## DOM 预算

2 + n（触发器 + 面板 + n 项；面板关闭时不渲染）。

## 动效

- 面板：`opacity` + `translateY(-4px→0)` 单向展开 200ms（v2 揭示型），无回弹。
- 箭头：`rotate(0→180deg)` 单向 200ms。
- 选中项靠文字颜色/字重区分，无位移动效。
- 曲线 `--jui-ease-decelerate`；`motion=none` 时瞬时；卸载清理定时器。

## 说明

`multiple` 为预留字段，当前版本不生效，不虚报多选能力。多列联动筛选将在后续版本以独立组件提供。

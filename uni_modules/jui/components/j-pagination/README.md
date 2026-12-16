# j-pagination 分页器

页码分页，滑动窗口展示当前页附近的页码。

## 用法

```vue
<j-pagination v-model="current" :total="100" :page-size="10" @change="onChange" />
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `modelValue` | `number` | `1` | 当前页，`v-model` |
| `total` | `number` | `0` | 总条数 |
| `pageSize` | `number` | `10` | 每页条数 |
| `maxPages` | `number` | `5` | 最多显示的页码按钮数 |

## Events

| 名称 | 载荷 | 说明 |
|---|---|---|
| `update:modelValue` | `number` | 页码变化 |
| `change` | `number` | 页码变化 |

## externalClass

`jui-pagination` / `jui-pagination-btn` / `jui-pagination-text`

## CSS 变量

`--jui-color-surface-muted`、`--jui-color-primary`、`--jui-color-text`、`--jui-color-text-inverse`

## DOM 预算

1（根）+ 2×页码数 + 2（上/下页按钮）。

## 说明

- 总页数 = `ceil(total / pageSize)`；`currentPage` 自动钳制到 `[1, totalPages]`。
- 页码窗口以当前页居中，首尾自动收缩，不显示省略号（保持 DOM 恒定、无动态宽度）。
- 无动效，当前页靠背景色与文字色区分（符合 v2 状态表达不靠位移）。
- 边界处上/下页按钮 `opacity 0.4` 且点击无效。

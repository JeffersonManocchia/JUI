# j-avatar 头像

展示用户头像，支持图片、文字缩写、默认占位三种形态。

## 用法

```vue
<j-avatar src="https://example.com/a.png" :size="48" />
<j-avatar text="JUI" :size="40" shape="square" />
<j-avatar :size="40" />  <!-- 默认占位 -->
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `src` | `string` | `''` | 图片地址，非空优先渲染 |
| `text` | `string` | `''` | 文字头像内容，`src` 为空时生效 |
| `size` | `number` | `40` | 直径 px，建议 4 的倍数 |
| `shape` | `string` | `'circle'` | `circle` / `square` |
| `fit` | `string` | `'cover'` | `cover` / `contain` / `fill` |

## Events

| 名称 | 说明 |
|---|---|
| `error` | 图片加载失败；组件自动降级到 text 或默认占位 |

## Slots

| 名称 | 说明 |
|---|---|
| `default` | 自定义头像内容，优先级最高（覆盖图片与文字） |

## externalClass

`jui-avatar` / `jui-avatar-image` / `jui-avatar-text`

## CSS 变量

`--jui-avatar-bg`、`--jui-avatar-color`、`--jui-radius-md`

## DOM 预算

1（图片或文字）+ 1 根容器 = 最多 2 节点。

## 说明

图片失败时不会显示破图，自动切换占位；无动效（纯展示，遵循 v2 不放大原则）。

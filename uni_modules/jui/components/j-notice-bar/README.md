# j-notice-bar 公告栏

顶部/内联公告条，支持多条轮播、类型配色与关闭。

## 用法

```vue
<j-notice-bar :texts="['公告一', '公告二']" type="info" closable @click="onItem" @close="onClose" />
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `texts` | `string[]` | 必填 | 公告文案列表，由业务提供 |
| `type` | `string` | `'info'` | `info` / `success` / `warning` |
| `closable` | `boolean` | `false` | 是否显示关闭按钮 |
| `scrollable` | `boolean` | `true` | 是否自动轮播 |
| `interval` | `number` | `3000` | 轮播间隔 ms |

## Events

| 名称 | 载荷 | 说明 |
|---|---|---|
| `click` | `index` | 点击某条公告 |
| `close` | — | 关闭动画结束后触发（200ms） |

## externalClass

`jui-notice-bar` / `jui-notice-bar-icon` / `jui-notice-bar-text` / `jui-notice-bar-close`

## CSS 变量

`--jui-notice-info-bg`、`--jui-notice-success-bg`、`--jui-notice-warning-bg`、`--jui-color-primary`

## DOM 预算

2 + n（图标 + viewport + n 条 text）。

## 动效

- 轮播：track 用 `translateX(-index*100%)` 单向滑移 280ms（v2 状态迁移），无回弹。
- 关闭：`opacity` + `translateY(-4px)` 单向淡出 200ms。
- 曲线统一 `--jui-ease-decelerate`。卸载清理轮播定时器。

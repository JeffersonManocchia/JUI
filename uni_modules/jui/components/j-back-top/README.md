# j-back-top 返回顶部

滚动超过阈值后显示的返回顶部按钮。组件只发事件，不直接操作页面滚动——由业务决定滚动方式。

## 用法

```vue
<j-back-top :scroll-top="scrollTop" :threshold="400" @click="goTop" />
```

```ts
function goTop(): void {
  uni.pageScrollTo({ scrollTop: 0, duration: 200 })
}
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `scrollTop` | `number` | `0` | 当前页面滚动位置，由业务传入 |
| `threshold` | `number` | `400` | 显示阈值 px |
| `bottom` | `number` | `24` | 距底部 px |
| `right` | `number` | `24` | 距右侧 px |

## Events

| 名称 | 说明 |
|---|---|
| `click` | 按钮点击（仅可见时触发） |

## externalClass

`jui-back-top` / `jui-back-top-arrow`

## CSS 变量

`--jui-back-top-bg`、`--jui-color-border`、`--jui-color-primary`、`--jui-ease-decelerate`

## DOM 预算

1（fixed 定位根 view + text 箭头，容器非拍平，text 可拍平）。

## 动效

显示/隐藏用 `opacity` + `translateY(4px→0)` 单向淡入（200ms，动效 v2 揭示型），**不缩放、不回弹**。曲线走 `--jui-ease-decelerate`。

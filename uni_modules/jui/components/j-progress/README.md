# j-progress 进度条

线性进度条，展示 0–100 的完成度。

## 用法

```vue
<j-progress :percentage="60" show-text />
<j-progress :percentage="progress" :stroke-width="8" active />
<j-progress :percentage="100">
  <text>已完成</text>  <!-- 自定义百分比文字 -->
</j-progress>
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `percentage` | `number` | `0` | 进度值，自动钳制到 0–100 |
| `showText` | `boolean` | `false` | 是否显示百分比文字 |
| `strokeWidth` | `number` | `6` | 轨道高度 px |
| `active` | `boolean` | `false` | 首次渲染是否从 0 推进到目标 |

## Events

| 名称 | 载荷 | 说明 |
|---|---|---|
| `change` | `number` | 进度变化后的值 |
| `finish` | — | 到达 100 时触发一次 |

## Slots

| 名称 | 说明 |
|---|---|
| `default` | 自定义文字，需 `showText=true` |

## externalClass

`jui-progress` / `jui-progress-track` / `jui-progress-bar` / `jui-progress-text`

## CSS 变量

`--jui-progress-track`、`--jui-progress-bar`、`--jui-color-text-secondary`

## DOM 预算

3（轨道 + 进度条 + 文字；`showText=false` 时为 2）。

## 动效

`active=true` 时进度条用 `scaleX` 单段滑移推进（200ms，动效 v2 单向无超调）；宽度恒为 100%，不触发布局。`motion=reduced/none` 时降级。

## 说明

百分比文字无脉冲动画。`percentage` 变化时同样单段滑移，卸载清理动画引用。

# j-count-down

倒计时。支持绝对时间戳或相对时长；内部用自校正 `setTimeout` 对齐整秒边界，避免长时间运行漂移。秒级变化只做极轻透明度反馈，不做 scale 脉冲。

## 用法

```html
<!-- 相对 60 秒 -->
<j-count-down :duration="60" format="mm:ss" @finish="onFinish" />

<!-- 绝对时间戳（毫秒） -->
<j-count-down :timestamp="endAt" format="DD天 HH:mm:ss" />

<!-- 手动控制 -->
<j-count-down ref="cd" :duration="90" :auto-start="false" />
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| timestamp | number | `0` | 目标时间戳（毫秒）；大于 0 时优先于 `duration` |
| duration | number | `0` | 剩余秒数 |
| autoStart | boolean | `true` | 挂载后自动开始 |
| format | string | `'HH:mm:ss'` | 显示格式，支持 `DD` / `HH` / `mm` / `ss` 占位符 |

## Events

| 事件 | 载荷 | 说明 |
|---|---|---|
| change | `{ days, hours, minutes, seconds, total }` | 每次秒数变化 |
| start | — | 开始计时 |
| stop | — | 手动暂停；归零结束不发此事件 |
| finish | — | 归零时触发一次 |

## Slots

无。显示文本由 `format` 生成。

## Methods（defineExpose）

| 方法 | 说明 |
|---|---|
| start() | 开始/继续；已结束时自动重置后开始 |
| pause() | 暂停并保留剩余秒数 |
| reset() | 重置为初始值，不自动开始 |

## externalClass

`jui-count-down-text`。根节点为 `text`，可直接透传 `class` / `style`。

## CSS 变量

`--jui-font-size-display`、`--jui-color-text`、`--jui-font-weight-medium`、`--jui-line-height-xl`。

## 实现要点

- DOM 预算 1 节点，根节点即 `text`，文字样式直接写在根节点。
- `timestamp` 模式下按 `Date.now()` 重新计算剩余秒数，不受休眠影响。
- 卸载时清理定时器；`motion === 'none'` 时不产生透明度反馈。
- 数值小于 10 自动补零；`DD` 超过 99 时按实际天数输出。

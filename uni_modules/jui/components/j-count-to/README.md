# j-count-to 数字滚动

数字从起始值平滑过渡到目标值，与 `j-count-down`（计时）互补。

## 用法

```vue
<j-count-to :value="12800" />
<j-count-to ref="num" :value="99.5" :decimals="1" separator="" :duration="1000" />
```

```ts
const num = ref<UniElement | null>(null)  // 实际为组件实例
// num.value?.start()
// num.value?.reset()
```

## Props

| 名称 | 类型 | 默认 | 说明 |
|---|---|---|---|
| `value` | `number` | `0` | 目标值 |
| `startVal` | `number` | `0` | 起始值 |
| `duration` | `number` | `1200` | 动画时长 ms |
| `decimals` | `number` | `0` | 小数位数 |
| `separator` | `string` | `','` | 千分位分隔符；传空串关闭 |
| `autoPlay` | `boolean` | `true` | 挂载后是否自动播放 |

## Events

| 名称 | 载荷 | 说明 |
|---|---|---|
| `change` | `number` | 当前显示值（每帧） |
| `finish` | `number` | 最终值 |

## Methods（defineExpose）

| 名称 | 说明 |
|---|---|
| `start()` | 从 `startVal` 播放到 `value` |
| `reset()` | 回到 `startVal` 并停止 |

## externalClass

`jui-count-to`

## CSS 变量

`--jui-font-size-display`、`--jui-color-text`

## DOM 预算

1（单根 text 节点）。

## 动效

数值缓动用减速函数 `1-(1-t)^3`（动效 v2 单调无超调），末端精确落在目标值；逐帧更新的是**数值文本**而非样式，不触发布局。高度变化时数字宽度跳变属预期。卸载取消 rAF；快速连改 `value` 不会叠加多个动画。

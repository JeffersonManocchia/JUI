# j-swipe-action

左滑显示操作项。手势阶段跟手更新 `transform`，松手后按动效语言 v2 单向滑行落位：展开 240ms / 收起 200ms，精确停在目标位置，**不做果冻回弹**。操作文字在主体启动 40ms 后错峰淡入 + 4px 微移。

## 用法

```html
<j-swipe-action
  :actions="[{ text: '删除', type: 'danger' }]"
  @action="onAction"
>
  <text>列表项内容</text>
</j-swipe-action>
```

## Props

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| actions | `SwipeAction[]` | `[]` | `{ text, type? }`，type 取 `default`/`primary`/`danger` |
| disabled | boolean | `false` | 禁用手势 |
| threshold | number | `0.3` | 松手展开阈值，按操作区宽度（80px）比例计算 |
| autoClose | boolean | `true` | 点击操作项后自动收起 |

## Events

| 事件 | 载荷 | 说明 |
|---|---|---|
| open | — | 展开完成触发 |
| close | — | 收起完成触发 |
| action | `{ index, item }` | 点击某个操作项 |

## Slots

| 名称 | 说明 |
|---|---|
| default | 列表项主体内容 |
| actions | 自定义操作区；存在时不渲染 `actions` prop 生成的按钮 |

## Methods（defineExpose）

| 方法 | 说明 |
|---|---|
| open() | 展开 |
| close() | 收起 |
| toggle() | 切换展开状态 |

## externalClass

`jui-swipe-root`、`jui-swipe-content`、`jui-swipe-actions`、`jui-swipe-action`。

## CSS 变量

`--jui-color-text-inverse`、`--jui-color-surface`、`--jui-color-primary`、`--jui-swipe-action-danger`、`--jui-radius-md`、`--jui-duration-fast/reveal/base`、`--jui-ease-decelerate`。

## 实现要点

- DOM 预算 2+n（操作区 + 内容区 + n 个操作按钮）。
- 触摸事件用 `UniTouchEvent.changedTouches[].clientX`；首次移动超过 6px 时做水平/垂直仲裁，垂直手势直接交还列表滚动。
- 阻尼边界：左侧最多超出操作区 20px，右侧最多 16px；松手后一律落位到 0 或 -80px。
- 错峰淡入用 CSS `transition` + 状态切换，40ms 延时由 `setTimeout` 控制，卸载时清理。
- 内容层 `will-change: transform` 且**不加 `flatten`**。
- 列表场景同屏最多 3 个展开动画；建议只展开当前项，其他项立即落位。

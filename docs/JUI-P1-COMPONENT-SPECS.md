# JUI P1 组件规范 v1.0

> 技术基线：uni-app x 蒸汽模式（Vapor-only），HBuilderX 5.25+，Vue3 组合式 API。
> 继承 `docs/JUI-P0-COMPONENT-SPECS.md` 第 0 节的 12 条通用契约，本文件不重复，只列差异与新增约束。
> 动效语言 v2「利落落位 Crisp & Certain」：单向无超调、快起稳停、位移对齐 4px。见 `docs/JUI-MOTION-SPEC.md`。

---

## 0. 分批策略

按真机验证成本从低到高分三批，每批一个 branch（`feat/p1-batchN`），验证通过后逐一合并 main：

| 批次 | 组件 | 特征 | 分支 |
|---|---|---|---|
| batch1 | avatar / progress / count-to | 纯展示，无手势无浮层 | `feat/p1-batch1` |
| batch2 | grid / pagination / back-top | 布局与导航，含滚动监听 | `feat/p1-batch2` |
| batch3 | notice-bar / action-sheet / drop-down | 浮层 / 命令式交互 | `feat/p1-batch3` |

---

## 1. 总览

| 组件 | 用途 | 受控值 | DOM 预算 | 关键事件 |
|---|---|---|---|---|
| `j-avatar` | 头像（图片/文字/图标） | — | 1–2 | `error` |
| `j-progress` | 线性进度条 | `percentage` | 3 | `change` / `finish` |
| `j-count-to` | 数字滚动 | `value` | 1 | `change` / `finish` |
| `j-grid` | 宫格布局 | — | 1+2n | `itemClick` |
| `j-pagination` | 分页器 | `v-model` | 1+2n | `change` |
| `j-back-top` | 返回顶部 | `scrollTop` | 1 | `click` |
| `j-notice-bar` | 公告栏 | — | 2+n | `click` / `close` |
| `j-action-sheet` | 操作面板 | `v-model:show` | 2+n | `select` / `cancel` / `close` |
| `j-drop-down` | 下拉筛选 | `v-model` | 2+n | `change` / `open` / `close` |

---

## 2. `j-avatar`

**定位**：展示用户头像，支持图片、文字缩写、默认占位三种形态。不封装圆形裁剪的 view 替代组件，用 `image` + 圆角实现。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `src` | `string` | `''` | 图片地址；非空优先渲染图片 |
| `text` | `string` | `''` | 文字头像内容（如姓名缩写）；`src` 为空时生效 |
| `size` | `number` | `40` | 直径，单位 px；对齐 4 的倍数 |
| `shape` | `'circle' \| 'square'` | `'circle'` | 形状 |
| `fit` | `'cover' \| 'contain' \| 'fill'` | `'cover'` | 图片填充模式，映射到 image 的 mode |

| Events | 载荷 | 说明 |
|---|---|---|
| `error` | — | 图片加载失败，业务可降级 |

| Slots | 说明 |
|---|---|
| `default` | 完全自定义头像内容，优先级最高 |

| externalClass | 作用节点 |
|---|---|
| `jui-avatar` | 根容器 |
| `jui-avatar-image` | 图片节点 |
| `jui-avatar-text` | 文字节点 |

**Token 挂钩**：`--jui-avatar-bg`、`--jui-avatar-color`、`--jui-radius-full`、`--jui-radius-md`。

**实现要点**：
- 单根节点 `view`，`overflow:hidden` + 圆角；非拍平（含 image）。
- 图片加载失败时切到 `text` 或默认占位，避免破图。
- `size` 通过内联 style 注入根节点，`font-size = size * 0.4`，居中。
- 无动效（纯展示）；不引入 hover 放大。

**验收**：三种形态各自正确；`src` 失败能降级；亮/暗两套；`size` 变化时布局不跳动。

---

## 3. `j-progress`

**定位**：线性进度条，展示 0–100 的完成度。不实现环形（需 canvas，属 P2）。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `percentage` | `number` | `0` | 进度值 0–100，超出自动钳制 |
| `showText` | `boolean` | `false` | 是否显示百分比文字 |
| `strokeWidth` | `number` | `6` | 轨道高度 px |
| `active` | `boolean` | `false` | 是否开启动画（首次渲染从 0 推进到目标） |

| Events | 载荷 | 说明 |
|---|---|---|
| `change` | `number` | 进度变化后的值 |
| `finish` | — | 进度达到 100 |

| Slots | 说明 |
|---|---|
| `default` | 自定义百分比文字，仅在 `showText=true` 时渲染 |

| externalClass | 作用节点 |
|---|---|
| `jui-progress` | 根容器 |
| `jui-progress-track` | 轨道 |
| `jui-progress-bar` | 进度条 |
| `jui-progress-text` | 百分比文字 |

**Token 挂钩**：`--jui-progress-track`、`--jui-progress-bar`、`--jui-color-primary`、`--jui-color-text-secondary`。

**实现要点**：
- 轨道 `view` 非拍平，进度条 `view` 用 `transform: scaleX(percentage/100)` + `transform-origin:left`，宽度始终 100%，避免改 width 触发布局。
- `active=true` 时首次挂载调用 `animateScaleX(bar, 0, p/100, DURATION_BASE, config.motion)`；后续 `percentage` 变化同样单段滑移，无回弹。
- 百分比文字用 `text` 节点，`font-size` 显式设置；不使用脉冲动画。
- `watch(() => props.percentage)` 驱动，`change` 在动画启动时发出，`finish` 在到达 100 时发出一次。

**验收**：`active=false` 时静态渲染到目标；动画仅 scaleX 无超调；钳制 0–100；卸载 cancel 动画。

---

## 4. `j-count-to`

**定位**：数字滚动动画，从起始值平滑过渡到目标值。与 `j-count-down` 互补（后者是计时，前者是数值增长）。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `value` | `number` | `0` | 目标值，`v-model` 语义只读展示 |
| `startVal` | `number` | `0` | 起始值 |
| `duration` | `number` | `1200` | 动画时长 ms（默认对齐 `--jui-duration-loop`） |
| `decimals` | `number` | `0` | 小数位数 |
| `separator` | `string` | `','` | 千分位分隔符；空串关闭 |
| `autoPlay` | `boolean` | `true` | 挂载后是否自动播放 |

| Events | 载荷 | 说明 |
|---|---|---|
| `change` | `number` | 当前显示值（每帧） |
| `finish` | `number` | 最终值 |

| Methods（defineExpose） | 说明 |
|---|---|
| `start()` | 从 `startVal` 播放到 `value` |
| `reset()` | 回到 `startVal` 并停止 |

| externalClass | 作用节点 |
|---|---|
| `jui-count-to` | 根 text 节点 |

**Token 挂钩**：`--jui-font-size-display`、`--jui-color-text`。

**实现要点**：
- 单根 `text` 节点，DOM 预算 1。
- **数字缓动用 `EASE_DECELERATE` 等价的减速函数**（`1 - (1-t)^3`），单调无超调，符合 v2 铁律；禁止弹性/回弹。
- 实现方式：`requestAnimationFrame` 逐帧计算当前值 → 更新 `displayText`（这是数值文本更新，非逐帧样式，符合契约第 7 条精神）；`duration` 到点精确落在目标值。
- 千分位与小数格式化在组件内完成；不写死中文。
- 卸载取消 rAF；`value` 变化且 `autoPlay=false` 时直接更新显示值不播放。

**验收**：单调不超调；末值精确；`decimals`/`separator` 正确；快速连改 `value` 不叠加多个 rAF。

---

## 5–7. batch2 组件契约（已实现）

### 5. `j-grid`
- 定位：宫格布局，替代 `uni-grid`。数据驱动，v-for 生成基础节点，不创建子组件（契约 6）。
- Props：`items: GridItem[]`（`{ text, icon?, value? }`）、`columns`（3）、`gutter`（0）、`border`（false）。
- 布局：flex-wrap + `width: 100%/columns` + `padding: gutter/2`（box-sizing border-box）；不依赖 CSS grid（跨平台更稳）。
- Slot：`item` 作用域 `{ item, index }`，覆盖默认图标+文字。
- Event：`itemClick({ item, index })`。无动效。

### 6. `j-pagination`
- 定位：页码分页，滑动窗口。
- Props：`modelValue`（1, v-model）、`total`（0）、`pageSize`（10）、`maxPages`（5）。
- 总页数 `ceil(total/pageSize)`；current 钳制 `[1, totalPages]`；页码窗口以当前页居中、首尾收缩，不显示省略号（DOM 恒定）。
- Events：`update:modelValue(number)`、`change(number)`。无动效，当前页靠背景/文字色区分。

### 7. `j-back-top`
- 定位：滚动超过阈值后显示返回顶部按钮。`scrollTop`、`threshold`（400）、`bottom`/`right`（24）。
- 显隐用 `opacity` + `translateY(4px→0)` 单向淡入（200ms v2 揭示型），不缩放、不回弹，曲线 `--jui-ease-decelerate`。
- 点击 emit `click`（仅可见时触发），由业务执行滚动；组件不直接操作页面滚动。fixed 定位容器非拍平。

---

## 8–10. batch3 组件契约（已实现）

> 三个浮层/交互组件的显隐动效统一用 CSS transition 驱动（与 `j-back-top` 一致），曲线 `--jui-ease-decelerate`，单向无超调；内部状态机 `rendered`/`active` 保证退出动画播完才移除节点。`motion=none` 时瞬时切换。文案全部由 props 传入，组件内零中文硬编码。

### 8. `j-notice-bar`
- Props：`texts: string[]`、`type`（info/success/warning）、`closable`、`scrollable`（true）、`interval`（3000）。
- 轮播：track `translateX(-index*100%)` 单向 280ms；关闭 `opacity`+`translateY(-4px)` 淡出 200ms。
- Events：`click(index)`、`close()`（动画结束触发）。卸载清理定时器。

### 9. `j-action-sheet`
- Props：`show`（v-model:show）、`actions: {text, disabled}[]`、`title`、`cancelText`。
- 进入：遮罩 opacity 0→1 + 面板 `translateY(100%→0)` 单向 240ms；退出反向，播完才 `rendered=false`。
- Events：`update:show(false)`、`select({action,index})`、`cancel()`、`close()`。disabled 项不触发。

### 10. `j-drop-down`
- Props：`modelValue`（v-model）、`options: {label,value}[]`、`label`、`multiple`（预留，当前单选不生效）。
- 面板 `opacity`+`translateY(-4px→0)` 单向 200ms；箭头 `rotate(0→180deg)`；选中靠颜色/字重无位移动效。
- Events：`update:modelValue`、`change`、`open()`、`close()`。卸载清理定时器。

---

## 11. 通用验收清单（P1 追加）

- [ ] 三批分别提交到 `feat/p1-batchN` 分支，不合并 main。
- [ ] 每个组件均有 README，props/events 与源码一致，不虚报。
- [ ] 动效全部单向无超调；`motion: 'none'|'reduced'` 降级正确。
- [ ] `gspush` 双端推送后，两平台 HEAD 一致。
- [ ] 真机验证通过的批次，再由老大指示合并 main。

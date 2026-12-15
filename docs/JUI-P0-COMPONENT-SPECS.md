# JUI P0 组件规范 v1.0

> 技术基线：uni-app x 蒸汽模式（Vapor-only），HBuilderX 5.25+，Vue3 组合式 API。
> 对应 Token：`docs/JUI-DESIGN-TOKENS.md` / `styles/tokens.css`。
> 本文件定义组件**对外契约与实现边界**，不含 easycom 注册与打包流程（阶段 4）。

---

## 0. 全组件通用契约

所有 P0 组件必须满足以下约束，逐条验收：

1. **单根节点**，保证父层 `class` / `style` 能透传到根节点。
2. `defineOptions({ styleIsolation: 'isolated', externalClasses: [...] })`；页面保持 `styleIsolation: 'app'`。
3. **props 不封装样式值**：不提供 `color` / `fontSize` / `radius` / `margin` 等样式属性；样式通过根节点 `class/style`、`externalClass`、CSS 变量覆盖。
4. **不写死文案**：所有提示文字由 slot 或业务 prop 提供，组件内不出现中文字符串。
5. 文字必须写在 `text` 组件上并显式设置 `font-size` / `color`；App 端样式不继承。
6. 所有满足拍平条件的 `view` / `text` / `image` 加 `flatten`；组件内部**不循环创建子 Vue 组件**，用 `v-for` 生成基础节点。
7. 高频样式变化（手势、动画）用 `UNIElement.style.setProperty()` 或 `UniElement.animate()`，禁止通过响应式 style 绑定逐帧驱动。
8. 动画只用 `transform` / `opacity`，不使用 `left/top/width/height` 逐帧变更，不依赖 `@keyframes`。
9. 组件方法通过 `defineExpose` 显式暴露；事件名使用 `update:modelValue` / `change` / `click` 等小写形式。
10. DOM 预算指组件自身渲染的节点数，**不含 slot 内容**；超出预算需在评审中说明原因。
11. 组件样式引用 Token 时写 `var(--jui-xxx, <亮色字面量>)`，兜底值防止未引入 `tokens.css` 时白屏。
12. 组件卸载时清理定时器、手势监听与 `UNIElement` 引用；不依赖 UTS 原生能力。

---

## 1. 总览

| 组件 | 用途 | 受控值 | DOM 预算 | 关键事件 |
|---|---|---|---|---|
| `j-card` | 内容卡片 | — | 4 | — |
| `j-search-bar` | 搜索输入 | `v-model` | 7 | `search` / `clear` |
| `j-steps` | 步骤条 | `current` | 3n+1 | `itemClick` |
| `j-swipe-action` | 左滑操作 | — | 2+n | `action` / `open` / `close` |
| `j-empty` | 空状态 | — | 3 | — |
| `j-skeleton` | 骨架屏 | `loading` | 1+n | — |
| `j-tabs` | 标签 / 分段器 | `v-model` | 2+n | `change` |
| `j-divider` | 分割线 | — | 1 / 3 | — |
| `j-read-more` | 展开收起 | `v-model` | 3 | `change` |
| `j-count-down` | 倒计时 | `timestamp`/`duration` | 1–3 | `change` / `finish` |

---

## 2. `j-card`

**定位**：通用内容卡片，替代 uni-ui 的 `uni-card`，默认中性、可被完全定制。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `title` | `string` | `''` | 标题；为空时不渲染标题节点 |
| `subtitle` | `string` | `''` | 副标题；为空时不渲染 |
| `bordered` | `boolean` | `true` | 是否显示 1px 描边 |

| Slots | 说明 |
|---|---|
| `header` | 覆盖整个头部区域 |
| `extra` | 头部右侧操作区 |
| `default` | 主体内容 |
| `footer` | 底部区域 |

| externalClass | 作用节点 |
|---|---|
| `jui-card-header` | 头部容器 |
| `jui-card-title` | 标题 text |
| `jui-card-subtitle` | 副标题 text |
| `jui-card-body` | 主体容器 |
| `jui-card-footer` | 底部容器 |

**Token 挂钩**：`--jui-card-bg`、`--jui-card-border`、`--jui-radius-lg`、`--jui-space-4`、`--jui-color-text`、`--jui-color-text-secondary`。

**实现要点**：
- 根节点背景与描边由组件样式控制，非拍平；内部 `view/text` 可拍平。
- `bordered=false` 时移除描边但仍保留背景，层级靠背景与间距表达。
- 不实现 hover 阴影动画（移动端无稳定 hover 语义）。

**验收**：亮/暗两套；无标题时节点数降为 2；slot 内容不影响内部样式隔离。

---

## 3. `j-search-bar`

**定位**：搜索输入框，替代 `uni-search-bar`，不含防抖与业务逻辑。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `modelValue` | `string` | `''` | 输入值，`v-model` |
| `placeholder` | `string` | `''` | 占位文案，由业务提供 |
| `disabled` | `boolean` | `false` | 禁用 |
| `clearable` | `boolean` | `true` | 是否显示清除按钮 |
| `maxlength` | `number` | `140` | 最大输入长度 |
| `confirmType` | `string` | `'search'` | 透传 input 的 confirm-type |

| Events | 载荷 | 说明 |
|---|---|---|
| `update:modelValue` | `string` | 输入变化 |
| `change` | `string` | 输入变化（同值，供事件式使用） |
| `search` | `string` | 点击确认/键盘搜索 |
| `clear` | — | 点击清除 |
| `focus` / `blur` | `FocusEvent` | 聚焦/失焦 |

| Slots | 说明 |
|---|---|
| `prefix` | 输入框左侧自定义区 |
| `suffix` | 输入框右侧、清除按钮前 |
| `action` | 最右侧操作（如"取消"文字按钮） |

| 方法（defineExpose） | 说明 |
|---|---|
| `focus()` / `blur()` | 聚焦/失焦 |
| `clear()` | 清空并触发 `clear` |

| externalClass | 作用节点 |
|---|---|
| `jui-search-icon` | 搜索图标 view |
| `jui-search-input` | input |
| `jui-search-placeholder` | 传给 input 的 `placeholder-class` |
| `jui-search-action` | 右侧操作区 |

**Token 挂钩**：`--jui-search-bg`、`--jui-radius-pill`、`--jui-size-xl`、`--jui-color-text-tertiary`、`--jui-color-text`。

**实现要点**：
- `input` 是原生组件，不可拍平；其余节点拍平。
- 搜索图标用 view + transform 画放大镜（圆形边框 + 旋转手柄），不引入字体/图片。
- `placeholder-class` 必须接收 `externalClass` 传入的类名；App 端 input class 使用 CSS 变量依赖 HBuilderX 5.25+。
- 不在组件内做防抖；`search` 事件只在确认时触发。

**验收**：清除按钮出现/消失正确；禁用态不触发事件；暗色下 placeholder 可读。

---

## 4. `j-steps`

**定位**：线性步骤条，替代 `uni-steps`，支持水平与垂直。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `items` | `Array<{title:string; description?:string; status?:'wait'\|'process'\|'finish'\|'error'}>` | 必填 | 步骤数据 |
| `current` | `number` | `0` | 当前步骤索引；`items[].status` 优先级更高 |
| `direction` | `'horizontal' \| 'vertical'` | `'horizontal'` | 排列方向 |

| Events | 载荷 | 说明 |
|---|---|---|
| `itemClick` | `{ index: number, item }` | 点击某一步 |

| externalClass | 作用节点 |
|---|---|
| `jui-steps-item` | 单个步骤容器 |
| `jui-steps-dot` | 圆点/序号 |
| `jui-steps-line` | 连接线 |
| `jui-steps-title` | 标题 text |
| `jui-steps-description` | 描述 text |

**Token 挂钩**：`--jui-color-primary`、`--jui-color-success`、`--jui-color-danger`、`--jui-color-text-tertiary`、`--jui-color-border`、`--jui-font-size-sm`、`--jui-font-size-md`。

**实现要点**：
- 一个组件内 `v-for` 生成节点，不创建 `j-step-item` 子组件。
- `finish` 状态用 view 边框旋转出对勾；`error` 用两根 view 旋转出叉号；不使用字体图标。
- 连接线用 `transform: scaleX/scaleY` 表达进度，不对 width/height 做动画。
- 水平模式节点数超过可视区时由业务外包 `scroll-view`，组件不内置滚动容器。

**验收**：20 步水平滚动无明显掉帧；`status` 覆盖 `current` 生效；无自定义文案硬编码。

---

## 5. `j-swipe-action`

**定位**：列表项左滑露出操作按钮，替代 `uni-swipe-action`。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `actions` | `Array<{text:string; type?:'default'\|'primary'\|'danger'}>` | 必填 | 右侧操作项；文案由业务提供 |
| `disabled` | `boolean` | `false` | 禁用滑动 |
| `threshold` | `number` | `0.3` | 触发展开的位移比例（0–1） |
| `autoClose` | `boolean` | `true` | 点击操作后自动收起 |

| Events | 载荷 | 说明 |
|---|---|---|
| `open` | — | 展开完成 |
| `close` | — | 收起完成 |
| `action` | `{ index: number, item }` | 点击某个操作 |

| Slots | 说明 |
|---|---|
| `default` | 列表项主体内容 |
| `actions` | 自定义操作区（覆盖 `actions` prop 渲染） |

| 方法 | 说明 |
|---|---|
| `open()` / `close()` / `toggle()` | 手动控制 |

| externalClass | 作用节点 |
|---|---|
| `jui-swipe-content` | 主体容器 |
| `jui-swipe-actions` | 操作区容器 |
| `jui-swipe-action` | 单个操作按钮 |

**Token 挂钩**：`--jui-swipe-action-width`、`--jui-swipe-action-danger`、`--jui-color-primary`、`--jui-color-surface`、`--jui-radius-md`。

**实现要点**：
- `touchmove` 中通过 `UNIElement.style.setProperty('transform', translateX(...))` 更新，不走 Vue diff。
- 展开/收起用 `UniElement.animate({ transform: [...] })`，缓动使用 `--jui-ease-out` 对应曲线。
- 一个方向只绑定一套手势；与 `list-view` 同方向滚动冲突时由业务用 `disabled` 控制，不做自动仲裁。
- 操作按钮宽度统一取 `--jui-swipe-action-width`；不同宽度用 `externalClass` 覆盖，不新增 width prop。
- `unmounted` 时清理手势监听与元素引用。

**验收**：连续快速滑动不抖动；`list-view` 中 100 项内存稳定；`danger` 类型在暗色下对比度足够。

---

## 6. `j-empty`

**定位**：空状态占位，替代 `uni-empty`，不内置插画与文案。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `description` | `string` | `''` | 描述文案，由业务提供 |
| `image` | `string` | `''` | 可选图片地址；为空时用默认几何图形占位 |

| Slots | 说明 |
|---|---|
| `icon` | 自定义图标区，优先于 `image` |
| `default` | 描述区，优先于 `description` |
| `footer` | 操作区（如重试按钮） |

| externalClass | 作用节点 |
|---|---|
| `jui-empty-icon` | 图标区 |
| `jui-empty-description` | 描述 text |
| `jui-empty-footer` | 操作区 |

**Token 挂钩**：`--jui-empty-icon-color`、`--jui-color-text-tertiary`、`--jui-space-4/5`、`--jui-font-size-md`。

**实现要点**：
- 默认图标用 view 画一个 48px 圆角方块 + 内部线条，不引入图片资产。
- 不提供默认中文文案；业务不传时图标下方不渲染节点。
- DOM 预算 3：图标容器、描述 text、操作容器。

**验收**：无文案时仅 1 个节点；`image` 与 `icon` 同时存在时 `icon` 优先。

---

## 7. `j-skeleton`

**定位**：加载骨架屏，替代 `uni-skeleton`，不预设业务版式。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `loading` | `boolean` | `true` | true 显示骨架，false 渲染 slot |
| `rows` | `number` | `3` | 文本行数 |
| `avatar` | `boolean` | `false` | 是否显示头像占位 |
| `animate` | `boolean` | `true` | 是否启用微光动画 |

| Slots | 说明 |
|---|---|
| `default` | `loading=false` 时的真实内容 |

| externalClass | 作用节点 |
|---|---|
| `jui-skeleton-avatar` | 头像占位 |
| `jui-skeleton-line` | 行占位 |
| `jui-skeleton-block` | 骨架根容器 |

**Token 挂钩**：`--jui-skeleton-base`、`--jui-skeleton-sheen`、`--jui-radius-md`、`--jui-radius-pill`、`--jui-duration-slow`。

**实现要点**：
- 所有占位块拍平。
- 微光用一个覆盖层 `view` 的 `transform: translateX()` 循环，由 `UniElement.animate` 驱动；**不**为每行单独开定时器。
- `animate=false` 时静态灰块，无动画节点。
- `loading=false` 时只渲染 slot，不保留骨架节点。

**验收**：20 个骨架同时存在不产生 20 个动画定时器；暗色下层次可辨。

---

## 8. `j-tabs`

**定位**：标签栏 / 分段器，合并 `uni-tab-bar` 与 `uni-segmented-control` 的缺口形态。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `items` | `Array<{label:string; value:string\|number; disabled?:boolean}>` | 必填 | 标签数据 |
| `modelValue` | `string \| number` | — | 当前值，`v-model` |
| `variant` | `'line' \| 'pill'` | `'line'` | 下划线 / 胶囊 |
| `scrollable` | `boolean` | `false` | 超出宽度时启用横向滚动 |

| Events | 载荷 | 说明 |
|---|---|---|
| `update:modelValue` | `string \| number` | 选中变化 |
| `change` | `{ value, index, item }` | 选中变化（含上下文） |

| 方法 | 说明 |
|---|---|
| `scrollTo(value)` | 将指定标签滚入可视区（需 `scrollable`） |

| externalClass | 作用节点 |
|---|---|
| `jui-tabs-list` | 标签容器 |
| `jui-tabs-item` | 单个标签 |
| `jui-tabs-label` | 标签 text |
| `jui-tabs-indicator` | 选中指示器 |

**Token 挂钩**：`--jui-tabs-indicator-color`、`--jui-tabs-track-color`、`--jui-color-text-secondary`、`--jui-font-size-md`、`--jui-space-4`。

**实现要点**：
- 指示器用 `transform: translateX() scaleX()` 移动，**不**动画 width/left。
- `variant='pill'` 时选中态用 `--jui-color-primary-bg` + `--jui-color-primary`，不额外增加节点。
- `scrollable=true` 时外层用 `scroll-view`，指示器位置需减去 scroll-left。
- `disabled` 项不触发事件，但保留可聚焦语义（由业务自行补充无障碍属性）。

**验收**：100 个标签横向滚动无卡顿；切换时指示器不跳变；暗色下 track 与 indicator 对比清晰。

---

## 9. `j-divider`

**定位**：分割线，替代 `uni-divider` / `uv-line`。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `direction` | `'horizontal' \| 'vertical'` | `'horizontal'` | 方向 |
| `dashed` | `boolean` | `false` | 虚线 |
| `text` | `string` | `''` | 中间文字，由业务提供 |

| Slots | 说明 |
|---|---|
| `default` | 替代 `text` 的自定义内容 |

| externalClass | 作用节点 |
|---|---|
| `jui-divider-line` | 线条 view |
| `jui-divider-text` | 文字 text |

**Token 挂钩**：`--jui-divider-color`、`--jui-border-width`、`--jui-color-text-tertiary`、`--jui-space-3`。

**实现要点**：
- 水平无文字时仅 1 个节点；有文字时 3 节点（左线、文字、右线）。
- 垂直时仅 1 节点，高度由业务 class/style 控制。
- 1px 线用 `height: 1px` + 背景色，不用 border  shorthand，避免 UCSS 兼容性问题。
- 不提供 `margin` props，间距由业务 class 控制。

**验收**：横向满宽；暗色下可见；文字不写死。

---

## 10. `j-read-more`

**定位**：长文本展开/收起，替代 `uni-expandable-text` 之外的 `uv-read-more` 形态。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `content` | `string` | `''` | 文本内容；也可用 default slot |
| `maxLines` | `number` | `3` | 收起时显示行数 |
| `expandText` | `string` | `''` | 展开按钮文案，由业务提供 |
| `collapseText` | `string` | `''` | 收起按钮文案，由业务提供 |
| `modelValue` | `boolean` | `false` | 是否展开，`v-model` |

| Events | 载荷 | 说明 |
|---|---|---|
| `update:modelValue` | `boolean` | 展开状态变化 |
| `change` | `boolean` | 同上 |

| Slots | 说明 |
|---|---|
| `default` | 自定义正文，优先于 `content` |
| `action` | 自定义展开/收起控件 |

| externalClass | 作用节点 |
|---|---|
| `jui-read-more-content` | 正文容器 |
| `jui-read-more-action` | 操作 text |

**Token 挂钩**：`--jui-read-more-link`、`--jui-font-size-md`、`--jui-line-height-md`、`--jui-space-2`。

**实现要点**：
- 收起用 `max-height = lineHeight × maxLines` + `overflow: hidden`，不依赖 `-webkit-line-clamp`。
- 展开时移除 `max-height`；高度变化只做一次排版，不对下方元素逐帧位移。
- 不内置任何「展开/收起」中文文案；未提供文案时可通过 `action` slot 自定义。

**验收**：长短文本两种路径；未提供操作文案时按钮不渲染；展开不引起下方列表抖动。

---

## 11. `j-count-down`

**定位**：倒计时，替代 `uni-countdown`，不带中文单位。

| Props | 类型 | 默认 | 说明 |
|---|---|---|---|
| `timestamp` | `number` | `0` | 目标时间（毫秒时间戳）；>0 时优先 |
| `duration` | `number` | `0` | 剩余秒数；`timestamp` 为 0 时生效 |
| `autoStart` | `boolean` | `true` | 是否自动开始 |
| `format` | `string` | `'HH:mm:ss'` | 支持 `DD` / `HH` / `mm` / `ss` 占位符 |

| Events | 载荷 | 说明 |
|---|---|---|
| `change` | `{ days, hours, minutes, seconds, total }` | 每秒变化 |
| `start` / `stop` / `finish` | — | 生命周期事件 |

| 方法（defineExpose） | 说明 |
|---|---|
| `start()` | 开始/继续 |
| `pause()` | 暂停 |
| `reset()` | 重置到初始值 |

| externalClass | 作用节点 |
|---|---|
| `jui-count-down-text` | 显示文本 |

**Token 挂钩**：`--jui-font-size-display`、`--jui-color-text`、`--jui-font-weight-medium`。

**实现要点**：
- 用自校正 `setTimeout` 对齐整秒，不用 `setInterval`，避免累积漂移。
- 文本每秒更新一次即可；**不**做逐帧刷新，不引入 `UniElement` 文本 API 复杂度。
- `unmounted` 必须清理定时器。
- 格式串中不出现中文；业务需要「天/时/分/秒」时自行通过 slot 或格式化函数提供。

**验收**：后台切回后时间正确；`pause`/`reset` 状态一致；到 0 只触发一次 `finish`。

---

## 12. 明确不实现（P0 范围外）

| 组件 | 不实现内容 | 原因 |
|---|---|---|
| `j-card` | hover 阴影动画 | 移动端无稳定 hover 语义 |
| `j-search-bar` | 防抖、联想建议 | 属业务逻辑 |
| `j-steps` | 自定义图标、点击跳转 | 保持 DOM 预算 |
| `j-swipe-action` | 手势跟手阻尼动画、嵌套滚动冲突自动处理 | 需 UniElement 精细调校，放 P1 |
| `j-empty` | 默认插图与默认中文文案 | 破坏中性原则 |
| `j-skeleton` | 预设业务版式模板 | 业务差异过大 |
| `j-tabs` | 手势跟手滑动切换 | P1 |
| `j-divider` | 渐变、阴影 | 审美基线不允许 |
| `j-read-more` | 富文本截断 | UCSS/rich-text 限制多 |
| `j-count-down` | 毫秒级滚动 | 性能与需求不匹配 |

---

## 13. 组件交付验收清单

每个 P0 组件进入阶段 5 前，必须提供：

1. `components/j-xxx/j-xxx.uvue` 源码，符合通用契约 12 条。
2. 该组件的 Token 挂钩清单与 `externalClass` 清单。
3. 亮色 / 暗色各一张截图或画廊页面。
4. Android、iOS、鸿蒙、H5、微信小程序五端冒烟结果。
5. DOM 节点数实测值，与本文预算对比。
6. README：props / events / slots / methods / externalClass / CSS 变量全覆盖示例。
7. 一条负面用例：不传任何业务文案时组件不出现中文。

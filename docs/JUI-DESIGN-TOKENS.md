# JUI Design Tokens v1.0

> 适用范围：JUI 核心包，Vapor-only，HBuilderX 5.25+。
> 目标：统一审美、可被业务完全覆盖、不牺牲 uni-app x 蒸汽模式性能。
> 配套文件：`styles/tokens.css`（可直接被 App.vue 引入）。

---

## 1. 硬约束（决定 Token 形态）

以下约束来自 uni-app x 官方文档，直接影响 Token 设计：

1. App 平台 CSS 自定义变量从 HBuilderX 4.71 起支持；`input`、`textarea`、`loading` 的 class 使用 CSS 变量需 HBuilderX 5.25+。JUI 基线因此定为 **5.25+**。
2. App 平台**不支持 `:root`**，蒸汽模式用 `page` 选择器替代。JUI 在 `page` 上定义默认令牌。
3. App 平台**不支持 `--a: var(--b)`**，也不支持回退值里再嵌 `var()`。因此所有 JUI Token 都是**字面量平铺**，不做语义别名链。
4. App 平台样式不继承：文字样式必须写在 `text` 组件上；Token 只提供值，组件必须显式 `font-size`、`color` 到 `text`，不能依赖父 `view`。
5. 组件默认 `styleIsolation: 'isolated'`；页面保持默认 `styleIsolation: 'app'`，否则 App.vue 中 `page` 上定义的变量不会向下继承。
6. App 端部分组件样式不支持 CSS 变量（历史版本中 `input`/`textarea` 的 placeholder 等）。JUI 不在组件内部依赖这些特殊伪类，统一用 `externalClass` + 字面量兜底。

**结论**：JUI 采用「全局语义令牌 + 必要组件令牌」两层平铺结构。业务换肤时覆盖令牌字面量，而不是改组件源码。

---

## 2. 命名规则

```
--jui-<category>-<role>[-<state>]
```

- `category`：`color` / `font` / `space` / `radius` / `border` / `shadow` / `motion` / `z` / `size` / `opacity`
- 组件级：`--jui-<component>-<part>-<property>`，例如 `--jui-tabs-indicator-color`
- 只允许小写字母、数字、连字符；不使用驼峰。
- 组件内部引用统一写 `var(--jui-xxx, <字面量兜底>)`，兜底值与亮色默认值相同。

---

## 3. 全局 Token 表

### 3.1 颜色（亮色默认值）

| Token | 值 | 用途 |
|---|---|---|
| `--jui-color-bg` | `#F7F8FA` | 页面底色 |
| `--jui-color-surface` | `#FFFFFF` | 卡片、弹层、输入区底色 |
| `--jui-color-surface-muted` | `#F1F3F6` | 次级填充、搜索框、骨架底 |
| `--jui-color-surface-hover` | `#F6F8FB` | 轻交互态 |
| `--jui-color-text` | `#1F2430` | 主文字 |
| `--jui-color-text-secondary` | `#5B6472` | 辅助文字 |
| `--jui-color-text-tertiary` | `#9AA3B2` | 占位、弱提示 |
| `--jui-color-text-inverse` | `#FFFFFF` | 反色文字 |
| `--jui-color-text-disabled` | `#B7BEC9` | 禁用文字 |
| `--jui-color-border` | `#E4E7ED` | 常规描边、分割线 |
| `--jui-color-border-strong` | `#C9CFD9` | 强调描边、图标弱态 |
| `--jui-color-primary` | `#2F62E5` | 主色、选中态 |
| `--jui-color-primary-hover` | `#2855CC` | 主色悬停 |
| `--jui-color-primary-active` | `#2146AB` | 主色按下 |
| `--jui-color-primary-bg` | `#EDF3FF` | 主色浅底 |
| `--jui-color-primary-border` | `#C7D7FF` | 主色浅描边 |
| `--jui-color-success` | `#16A36A` | 成功 |
| `--jui-color-success-bg` | `#E8F7F0` | 成功浅底 |
| `--jui-color-warning` | `#E89B18` | 警告 |
| `--jui-color-warning-bg` | `#FFF6E5` | 警告浅底 |
| `--jui-color-danger` | `#E5484D` | 危险、删除 |
| `--jui-color-danger-bg` | `#FDEEF0` | 危险浅底 |
| `--jui-color-overlay` | `rgba(15,23,42,0.45)` | 遮罩 |

### 3.2 颜色（暗色覆盖值）

在页面根节点加 `.jui-theme-dark`，或直接覆盖 `page` 上的同名令牌。以下为暗色全套字面量，必须整组替换（因 App 不支持变量别名）。

| Token | 暗色值 |
|---|---|
| `--jui-color-bg` | `#14161A` |
| `--jui-color-surface` | `#1E2128` |
| `--jui-color-surface-muted` | `#272B34` |
| `--jui-color-surface-hover` | `#2E333D` |
| `--jui-color-text` | `#F5F7FA` |
| `--jui-color-text-secondary` | `#AAB2C0` |
| `--jui-color-text-tertiary` | `#7B8494` |
| `--jui-color-text-inverse` | `#10131A` |
| `--jui-color-text-disabled` | `#5A6270` |
| `--jui-color-border` | `#303541` |
| `--jui-color-border-strong` | `#434A57` |
| `--jui-color-primary` | `#7FA2FF` |
| `--jui-color-primary-hover` | `#9AB5FF` |
| `--jui-color-primary-active` | `#6689E8` |
| `--jui-color-primary-bg` | `#1C2A4D` |
| `--jui-color-primary-border` | `#314676` |
| `--jui-color-success` | `#4ADE80` |
| `--jui-color-success-bg` | `#14342A` |
| `--jui-color-warning` | `#F6C56B` |
| `--jui-color-warning-bg` | `#3A2E16` |
| `--jui-color-danger` | `#FF7B81` |
| `--jui-color-danger-bg` | `#3D1E22` |
| `--jui-color-overlay` | `rgba(0,0,0,0.60)` |

### 3.3 字体

| Token | 值 | 说明 |
|---|---|---|
| `--jui-font-family` | `-apple-system, BlinkMacSystemFont, "PingFang SC", "Microsoft YaHei", "Helvetica Neue", Arial, sans-serif` | 不引入字体文件 |
| `--jui-font-size-xs` | `12px` | 辅助、角标 |
| `--jui-font-size-sm` | `13px` | 次要信息 |
| `--jui-font-size-md` | `14px` | 正文默认 |
| `--jui-font-size-lg` | `16px` | 标题、按钮 |
| `--jui-font-size-xl` | `18px` | 区块标题 |
| `--jui-font-size-xxl` | `22px` | 页面级标题 |
| `--jui-font-size-display` | `28px` | 数字展示 |
| `--jui-font-weight-regular` | `400` | 常规 |
| `--jui-font-weight-medium` | `500` | 强调 |
| `--jui-font-weight-semibold` | `600` | 标题 |
| `--jui-line-height-xs` | `16px` | 配 12px |
| `--jui-line-height-sm` | `18px` | 配 13px |
| `--jui-line-height-md` | `20px` | 配 14px |
| `--jui-line-height-lg` | `24px` | 配 16px |
| `--jui-line-height-xl` | `28px` | 配 18–22px |

> 说明：字号与行高用 `px` 而非 `rpx`，保证不同屏宽下阅读尺度一致，且符合官方「px 性能优于 rpx」的建议。

### 3.4 间距

| Token | 值 | Token | 值 |
|---|---|---|---|
| `--jui-space-0` | `0` | `--jui-space-1` | `4px` |
| `--jui-space-2` | `8px` | `--jui-space-3` | `12px` |
| `--jui-space-4` | `16px` | `--jui-space-5` | `24px` |
| `--jui-space-6` | `32px` | `--jui-space-7` | `48px` |

### 3.5 圆角

| Token | 值 | 用途 |
|---|---|---|
| `--jui-radius-xs` | `4px` | 小标签 |
| `--jui-radius-sm` | `6px` | 输入框内元素 |
| `--jui-radius-md` | `8px` | 按钮、小卡片 |
| `--jui-radius-lg` | `12px` | 卡片默认 |
| `--jui-radius-xl` | `16px` | 大面板、弹层 |
| `--jui-radius-pill` | `999px` | 胶囊、头像 |

### 3.6 描边、阴影、层级、动效

| 类别 | Token | 值 |
|---|---|---|
| 描边 | `--jui-border-width` | `1px` |
| 描边 | `--jui-border-width-strong` | `2px` |
| 阴影 | `--jui-shadow-1` | `0 2px 8px rgba(31,36,48,0.08)` |
| 阴影 | `--jui-shadow-2` | `0 8px 24px rgba(31,36,48,0.12)` |
| 阴影 | `--jui-shadow-focus` | `0 0 0 3px rgba(47,98,229,0.18)` |
| 层级 | `--jui-z-sticky` | `100` |
| 层级 | `--jui-z-dropdown` | `1000` |
| 层级 | `--jui-z-overlay` | `1100` |
| 层级 | `--jui-z-popup` | `1200` |
| 层级 | `--jui-z-toast` | `1300` |
| 层级 | `--jui-z-modal` | `1400` |
| 动效 | `--jui-duration-tap` | `120ms` |
| 动效 | `--jui-duration-fast` | `140ms` |
| 动效 | `--jui-duration-base` | `200ms` |
| 动效 | `--jui-duration-reveal` | `240ms` |
| 动效 | `--jui-duration-loop` | `1200ms` |
| 动效 | `--jui-ease-decelerate` | `cubic-bezier(0.22,1,0.36,1)`（仅减速，无超调） |
| 动效 | `--jui-ease-standard` | `cubic-bezier(0.4,0,0.2,1)`（颜色 / 透明度） |
| 动效 | `--jui-ease-breathe` | `cubic-bezier(0.4,0,0.6,1)`（循环微光） |

> 动效语言 v2「利落落位」：单向、快起、确定，禁止任何超调 / 弹性曲线。完整规范见 `docs/JUI-MOTION-SPEC.md`。
| 透明度 | `--jui-opacity-disabled` | `0.5` |

> 阴影仅作为可选增强。App 端若平台表现不一致，优先用 `--jui-color-border` + 背景色区分层级，不把阴影作为唯一层级线索。

### 3.7 尺寸

| Token | 值 | 用途 |
|---|---|---|
| `--jui-size-xs` | `24px` | 角标、极小标签 |
| `--jui-size-sm` | `28px` | 紧凑控件 |
| `--jui-size-md` | `36px` | 默认控件高度 |
| `--jui-size-lg` | `44px` | 主操作、最小触控目标 |
| `--jui-size-xl` | `52px` | 大按钮、搜索栏 |
| `--jui-touch-min` | `44px` | 可点击区域下限 |
| `--jui-icon-sm` | `14px` | 小图标 |
| `--jui-icon-md` | `18px` | 常规图标 |
| `--jui-icon-lg` | `24px` | 大图标 |

---

## 4. 组件级 Token（首批）

这些令牌与全局令牌一样**平铺定义**，不写 `var()` 别名。业务覆盖时应整组覆盖亮/暗两套。

| Token | 亮色 | 暗色 | 所属组件 |
|---|---|---|---|
| `--jui-card-bg` | `#FFFFFF` | `#1E2128` | j-card |
| `--jui-card-border` | `#E4E7ED` | `#303541` | j-card |
| `--jui-search-bg` | `#F1F3F6` | `#272B34` | j-search-bar |
| `--jui-tabs-indicator-color` | `#2F62E5` | `#7FA2FF` | j-tabs |
| `--jui-tabs-track-color` | `#E4E7ED` | `#303541` | j-tabs |
| `--jui-divider-color` | `#E4E7ED` | `#303541` | j-divider |
| `--jui-skeleton-base` | `#EEF1F5` | `#2B3039` | j-skeleton |
| `--jui-skeleton-sheen` | `#F8FAFC` | `#373E49` | j-skeleton |
| `--jui-swipe-action-width` | `80px` | `80px` | j-swipe-action |
| `--jui-swipe-action-danger` | `#E5484D` | `#FF7B81` | j-swipe-action |
| `--jui-read-more-link` | `#2F62E5` | `#7FA2FF` | j-read-more |
| `--jui-empty-icon-color` | `#C9CFD9` | `#434A57` | j-empty |

---

## 5. 主题与覆盖策略

优先级从低到高：

1. `styles/tokens.css` 默认值（亮色定义在 `page`，暗色定义在 `.jui-theme-dark`）。
2. 业务在 `page` 上覆盖全局令牌（整体换肤）。
3. 业务在页面根容器加 `.jui-theme-dark` 切换暗色组。
4. 业务给组件传 `class` / `style` 修改根节点。
5. 业务通过 `externalClass` 修改子节点。
6. 业务在组件外层定义同名 CSS 变量，覆盖组件级令牌。

**禁止**：用属性选择器、后代选择器、`/deep/`、`::v-deep` 改组件内部样式；App 端不支持。

**暗色实现建议**：`.jui-theme-dark` 作为页面根 view 的 class，内部整组覆盖上表暗色字面量。若目标平台支持 `prefers-color-scheme`，业务可自行加媒体查询，但必须同样整组覆盖字面量。

---

## 6. 审美基线（验收用）

- 中性底 + 单一主色，主色只用于「选中 / 主操作 / 链接」，不用于大面积装饰。
- 圆角默认 12px，卡片 12px，面板 16px，胶囊 999px；不混用 4px 与 20px 于同一层级。
- 字阶只用 12/13/14/16/18/22/28，正文 14px，行高 20px。
- 间距只用 4 的倍数，卡片内边距 16px，区块间距 24px。
- 阴影最多两层，且必须同时有描边兜底。
- 组件不内置任何中文文案；文案由 slot 或业务 prop 提供。
- 图标优先用 view + transform / svg 代码，不引入图标字体文件。

---

## 7. 变更规则

- Token 新增需同时给出亮色值、暗色值、用途、所属组件。
- 修改已有 Token 值视为 breaking change，需升 minor 版本并在更新日志标注。
- 组件不得私自新增与命名规则不符的局部变量。
- 任何 Token 调整后，需重跑 P0 组件画廊的亮/暗两套视觉回归。

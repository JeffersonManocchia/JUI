# JUI

![license](https://img.shields.io/badge/license-MIT-blue.svg)
![version](https://img.shields.io/badge/version-v0.1.0-green.svg)
![uni-app x](https://img.shields.io/badge/uni--app%20x-Vapor-4F62CD.svg)

> 面向 **uni-app x 蒸汽模式（Vapor）** 的轻量业务组件库。补齐 uni-ui x 的组件空缺，沿用年轻、克制的视觉语言，把性能约束写进每一个组件。

**当前状态**：P0 十组件 + P1 九组件 + P2 命令式三 API 已实现 · Vapor-only · MIT · v0.1.0
**验证状态**：Android 真机 / 微信小程序 / H5（VDOM）已通过 · iOS / HarmonyOS / Web Vapor 尚未验证（详见[平台支持](#平台支持)）

---

## JUI (English)

JUI is a lightweight business component library for **uni-app x Vapor**. It fills the gaps left by the built-in uni-ui x set — cards, search bars, steps, empty states, skeletons, swipe actions — with a clean, youth-oriented visual language and the same performance discipline as the framework itself.

- Vapor-only, Vue 3 Composition API; no VDOM mode, no native UTS components
- One source, two consumption paths: easycom on-demand by default, `app.use(JUI)` for configuration only
- Token-based theming with light/dark values and CSS-variable overrides
- One motion language — **Crisp & Certain**: directional, fast-start, deterministic, no overshoot
- 22 components/APIs implemented (10 P0 + 9 P1 + 3 imperative APIs), with per-component docs and a runnable demo project

MIT licensed. Details in the Chinese sections below.

---

## 为什么做这套库

uni-app x 自带组件覆盖基础场景，但业务开发中常用的卡片、搜索栏、步骤条、空状态、骨架屏、左滑操作等仍需自行实现。uv-ui 的组件语义与视觉节奏更贴近业务，但其官方版本不支持 uni-app x，第三方移植版又带来许可、维护与版本耦合成本。

JUI 的做法是：**参考 uv-ui 的组件语义与视觉节奏，在 uni-app x Vapor 下自研实现**，不做代码照搬。库名与前缀为 `JUI` / `j-`，保持纯 uvue，不引入原生 UTS 组件。

## 核心特性

1. **双安装，同源实现**
   默认走 easycom 按需引入，模板写 `<j-card>` 即可，未使用的组件不进产物；`app.use(JUI, options)` 只注入全局配置，不批量注册组件。两条路径共用同一份 `j-xxx.uvue`。

2. **可量化的性能纪律**
   每个组件标注 DOM 预算；可拍平的 `view/text` 一律 `flatten`；手势跟手用 `UniElement.style.setProperty` 跳过 Vue diff；动画只改 `transform` / `opacity`，集中在 `motion.uts`，不在组件内复制关键帧。

3. **统一的设计系统**
   全局 Token → 组件 Token → 实例级 CSS 变量覆盖。亮/暗双套字面量令牌，所有 `var()` 带兜底值；组件内不写死颜色和文案，根节点吃 `class/style`，子节点走 `externalClass`。

4. **明确的动效语言：Crisp & Certain（利落落位）**
   单向、快起、确定。禁用 back / elastic / spring 与一切「越过目标再修正」的曲线；精致感由辅助元素 40ms 错峰淡入提供。支持 `full` / `reduced` / `none` 三档。

5. **面向发布而非演示**
   插件市场与 npm 双通道同源规划，逐组件 README、示例工程、工程契约与动效规范齐备。

## 预览

以下为仓库内 HTML 文件。代码托管平台不会渲染 HTML，请在本地用浏览器打开：

- `docs/JUI-P0-GALLERY.html` — 10 个组件的视觉与手感复刻，含亮暗切换与 DOM 预算标注
- `docs/JUI-INTERACTION-DEMO.html` — 六类动效的交互示例与曲线对比
- `docs/JUI-P0-VISUAL-DRAFT.html` — 早期视觉方案留档

> 以上 HTML 用于审阅审美与手感，不是组件运行时。真实源码见 `uni_modules/jui/components/`。

## 安装

### uni_modules（推荐）

将 `uni_modules/jui` 目录复制到项目 `uni_modules/` 下，或在 HBuilderX 中导入该插件。若 easycom 未自动识别，在 `pages.json` 声明：

```json
{
  "easycom": {
    "autoscan": true,
    "custom": {
      "^j-(.*)": "uni_modules/jui/components/j-$1/j-$1.uvue"
    }
  }
}
```

模板中直接使用，不需要 `import`，也不需要 `app.use`：

```html
<j-card title="订单概览" subtitle="今日 12 笔">
  <text>卡片正文</text>
</j-card>
```

### npm

npm 发布规划中。发布后将提供与 uni_modules 完全一致的目录镜像，版本号严格同步。

## 快速开始

`main.uts`（全局配置为可选项）：

```ts
import App from './App.uvue'
import { createSSRApp } from 'vue'
import JUI from '@/uni_modules/jui'

export function createApp() {
  const app = createSSRApp(App)
  app.use(JUI, { theme: 'light', motion: 'full' })
  return { app }
}
```

`App.uvue`（令牌全局只引入一次）：

```css
@import url("./uni_modules/jui/styles/tokens.css");
```

> 蒸汽模式不支持 `app.config.globalProperties`，JUI 不挂载 `$jui`。组件通过 `useJuiConfig()` 读取配置，宿主可用 `inject('jui')` 或 `getJuiConfig()`。

本仓库根目录本身就是一个可运行的示例工程，包含全部 10 个组件的演示页面。

## 组件清单（P0）

| 组件 | 说明 | 分类 | DOM 预算 |
|---|---|---|---|
| [j-card](uni_modules/jui/components/j-card/README.md) | 卡片容器，标题 / 副标题 / 额外区 / 底部 | 静态 | 2–7 |
| [j-search-bar](uni_modules/jui/components/j-search-bar/README.md) | 搜索框，v-model + 搜索 / 清除 / 焦点 | 交互 | 5–7 |
| [j-steps](uni_modules/jui/components/j-steps/README.md) | 步骤条，水平 / 垂直 + 状态覆盖 | 数据 | 2+n |
| [j-swipe-action](uni_modules/jui/components/j-swipe-action/README.md) | 左滑操作，跟手 + 单向滑行落位 | 手势 | 2+n |
| [j-empty](uni_modules/jui/components/j-empty/README.md) | 空状态，插图 / 文案 / 操作区 | 静态 | 3–4 |
| [j-skeleton](uni_modules/jui/components/j-skeleton/README.md) | 骨架屏，单循环微光 + 插槽替换 | 数据 | 2+n |
| [j-tabs](uni_modules/jui/components/j-tabs/README.md) | 标签页，下划线 / 胶囊，单段滑移 | 交互 | 2+n |
| [j-divider](uni_modules/jui/components/j-divider/README.md) | 分割线，水平 / 垂直 / 文字 | 静态 | 1–3 |
| [j-read-more](uni_modules/jui/components/j-read-more/README.md) | 展开收起，v-model 控制 | 交互 | 2–4 |
| [j-count-down](uni_modules/jui/components/j-count-down/README.md) | 倒计时，自校正整秒 + start/pause/reset | 数据 | 1 |

## 组件清单（P1）

P1 按验证成本分三批开发，逐批在独立分支交付，真机验证通过后合并 main。当前 **P1 九组件全部实现**（分布在 batch1/2/3 三个分支，待验证后逐一合并）：

| 组件 | 说明 | 分类 | DOM 预算 | 批次 |
|---|---|---|---|---|
| [j-avatar](uni_modules/jui/components/j-avatar/README.md) | 头像，图片 / 文字 / 占位三态 + 失败降级 | 静态 | 1–2 | batch1 ✅ |
| [j-progress](uni_modules/jui/components/j-progress/README.md) | 线性进度，scaleX 单向推进 + 自定义文字 | 数据 | 2–3 | batch1 ✅ |
| [j-count-to](uni_modules/jui/components/j-count-to/README.md) | 数字滚动，减速无超调 + 千分位 | 数据 | 1 | batch1 ✅ |
| [j-grid](uni_modules/jui/components/j-grid/README.md) | 宫格，数据驱动 + item 作用域插槽 | 布局 | 1+3n | batch2 ✅ |
| [j-pagination](uni_modules/jui/components/j-pagination/README.md) | 分页，滑动窗口页码 + v-model | 导航 | 1+2n | batch2 ✅ |
| [j-back-top](uni_modules/jui/components/j-back-top/README.md) | 返回顶部，阈值显隐 + 淡入 | 导航 | 1 | batch2 ✅ |
| [j-notice-bar](uni_modules/jui/components/j-notice-bar/README.md) | 公告栏，多条轮播 + 类型配色 + 关闭 | 浮层 | 2+n | batch3 ✅ |
| [j-action-sheet](uni_modules/jui/components/j-action-sheet/README.md) | 底部操作面板，遮罩 + 单向滑入 | 浮层 | 2+2n | batch3 ✅ |
| [j-drop-down](uni_modules/jui/components/j-drop-down/README.md) | 下拉筛选，v-model + 单向展开 | 浮层 | 2+n | batch3 ✅ |

完整契约见 [P1 组件规范](docs/JUI-P1-COMPONENT-SPECS.md)。

## 组件清单（P2）

P2 为命令式 API 组件：模块级 reactive store + 全局挂载一次 `<j-feedback-host />`，业务只调函数、不写浮层 DOM。分两批交付于独立分支，待验证后合并为 `p2`。

| API / 组件 | 说明 | 分类 | DOM 预算 | 批次 |
|---|---|---|---|---|
| `jui.showToast()` | 轻提示，五类型 + 三位置 + 加载态 | 命令式 | 2–3 | batch1 ✅ |
| `jui.showNotify()` | 顶部通知条，类型配色 + 可点击 | 命令式 | 2–3 | batch1 ✅ |
| [j-feedback-host](uni_modules/jui/components/j-feedback-host/README.md) | 三类浮层渲染宿主，全局挂载一次 | 宿主 | 1 常驻 | batch1 ✅ |
| `jui.showModal()` | 模态框，遮罩 + 确认/取消回调 | 命令式 | 4+n | batch2 ✅ |

调用方式：`import { jui } from '@/uni_modules/jui'`。完整契约见 [P2 组件规范](docs/JUI-P2-COMPONENT-SPECS.md)。二维码、条形码、签名板等需原生 UTS 的组件不进入核心包，后续以独立 companion 插件按需提供。

## 真机验证

19 个组件 × 五端的逐项验证清单见 [JUI 真机验证清单](docs/JUI-DEVICE-TEST-CHECKLIST.md)，含动效检查、性能预算与问题记录表。分支验证通过后按 batch1 → batch2 → batch3 合并为 `p1`，P2 合并为 `p2`，最后由维护者确认后并入 main。

## 设计语言

**视觉**：中性底色 + 单一主色 `#2F62E5`，12px 圆角，14px 正文，间距取 4 的倍数，克制阴影。

**动效**：从视觉语言推导出三条铁律。

1. 单向无超调——只朝目标方向运动，末端精确停住。
2. 快起稳停——只用减速曲线 `cubic-bezier(0.22, 1, 0.36, 1)`，靠速度变化表达顺滑。
3. 位移对齐 4px 网格。

六类交互共用这套语言：反馈型（按压 120ms 状态跟随）、状态迁移（tabs 指示器 200ms 滑移）、揭示型（swipe 240ms 落位）、焦点型（搜索框 140ms 底色描边）、入场/退出（淡入上浮）、持续型（骨架微光 1200ms）。

## 文档

以下均为仓库内 Markdown 文档，推送到 Gitee / GitHub 后可直接在线阅读：

- [设计 Token](docs/JUI-DESIGN-TOKENS.md)
- [P0 组件契约](docs/JUI-P0-COMPONENT-SPECS.md)
- [P1 组件契约](docs/JUI-P1-COMPONENT-SPECS.md)
- [P2 组件契约](docs/JUI-P2-COMPONENT-SPECS.md)
- [真机验证清单](docs/JUI-DEVICE-TEST-CHECKLIST.md)
- [动效语言 v2](docs/JUI-MOTION-SPEC.md)
- [工程结构与契约](docs/JUI-STAGE4-ENGINEERING.md)
- [插件包说明](uni_modules/jui/readme.md)

## 平台支持

> 图例：✅ 已验证通过 ｜ ⏳ 尚未验证 ｜ ⚠️ 部分验证 / 有环境依赖

| 平台 | 验证状态 | 说明 |
|---|---|---|
| App · Android | ✅ 已验证 | 真机通过（OnePlus PJX110 / Android 17，12/12 用例；B-01~B-03 已修） |
| 微信小程序 | ✅ 已验证 | 真实运行时通过（JUI-TEST 5/5、乡村互联 8/8）；宫格 `#item` 插槽单列问题已定位（L-03），工程侧 flex 兜底可行 |
| H5（VDOM 模式） | ✅ 已验证 | headless Chrome + CDP 全量通过（JUI-TEST 11/11、乡村互联 16/16） |
| H5（Vapor 模式） | ⏳ 尚未验证 | 需 HBuilderX 5.41+；当前 5.39 仅跑 VDOM 模式，非 Vapor 目标态 |
| App · iOS | ⏳ 尚未验证 | 代码已适配，待真机验证 |
| App · HarmonyOS | ⏳ 尚未验证 | 代码已适配（动画元素不拍平），待真机验证 |

**尚未验证**：iOS、HarmonyOS 真机；Web Vapor 模式（环境依赖 HBuilderX 5.41+）。**尚未实测**：DOM 预算与帧率量化。逐端验证进度与问题记录见 [真机验证清单](docs/JUI-DEVICE-TEST-CHECKLIST.md)。

## 路线图

- **v0.1（当前）**：P0 十组件 + P1 九组件 + P2 命令式三 API 实现、设计 Token、动效语言 v2、示例工程与文档
- **v0.2（进行中）**：JUI-TEST H5 验证已完成、Android 真机冒烟通过、H5/小程序全量自动化复跑；剩余 iOS/HarmonyOS 真机与 Web Vapor（待 HBuilderX 5.41+）
- **v0.3**：npm 发布、组件文档站、从 uni-ui / uv-ui 的迁移说明
- **后续**：原生能力以 companion 插件形式按需扩展，不进入核心包

## 许可

MIT © 2026 joe。详见 [LICENSE](./LICENSE)。

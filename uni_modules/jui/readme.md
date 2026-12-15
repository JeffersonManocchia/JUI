# JUI

面向 **uni-app x 蒸汽模式（Vapor）** 的轻量业务组件库。补齐 uni-ui x 未覆盖的常用业务组件，视觉语言为「简洁、年轻化、克制」，动效语言为 **Crisp & Certain（利落落位）**：单向、快起、确定，无弹性回弹。

- 版本：`0.1.0`（P0 首批 10 个组件）
- 许可：MIT
- 依赖：HBuilderX **5.25+**（`input` 等组件的 CSS 变量需 5.25+）；推荐 5.38+
- 技术基线：Vapor-only，Vue3 组合式 API；不使用 VDOM 模式，不含原生 UTS 组件

## 特性

1. **同一份源码，两种安装**：easycom 按需引入为默认路径；`app.use(JUI, options)` 只注入配置，不批量注册组件。
2. **性能纪律**：单根节点、可拍平节点一律 `flatten`、动画只改 `transform`/`opacity`、通过 `UniElement.animate()` 执行，不经 Vue 响应式 diff。
3. **样式契约**：根吃 `class/style`，子节点走 `externalClass`，细节走 `--jui-*` CSS 变量；组件内不写死颜色和文案。
4. **动效统一**：所有时长与曲线集中在 `motion.uts`，支持 `full` / `reduced` / `none` 三档。

## 安装

### 方式一：uni_modules（推荐）

将 `uni_modules/jui` 目录复制到项目的 `uni_modules/` 下。HBuilderX 会自动识别 `package.json` 中的 easycom 规则。若未识别，在 `pages.json` 中显式声明：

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

模板中直接使用，无需 `import`、无需 `app.use`：

```html
<j-card title="订单概览">
  <text>内容</text>
</j-card>
```

### 方式二：npm

```bash
npm install jui --save
```

npm 安装后仍需在项目 `pages.json` 配置上面的 easycom 规则，并确保解析路径指向实际安装位置。

## 全局配置（可选）

`main.uts`：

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

> 蒸汽模式不支持 `app.config.globalProperties`，因此本插件不挂载 `$jui`。组件通过 `useJuiConfig()` 读取配置；宿主可通过 `inject('jui')` 或 `getJuiConfig()` 获取同一份配置。

## 样式令牌

在 `App.uvue` 中引入一次，**不要在组件内重复引入**：

```css
@import url("./uni_modules/jui/styles/tokens.css");
```

所有令牌均带字面量兜底，即使不引入令牌文件组件也能正常渲染。暗色模式：给页面根容器加 `.jui-theme-dark`，或自行覆盖 `page` 上的 `--jui-*` 变量。完整令牌表见项目 `docs/JUI-DESIGN-TOKENS.md`。

## 组件清单（P0）

| 组件 | 说明 | 分类 | DOM 预算 |
|---|---|---|---|
| [j-card](components/j-card/README.md) | 卡片容器，支持标题/副标题/额外区/底部 | 静态 | 2–7 |
| [j-search-bar](components/j-search-bar/README.md) | 搜索框，v-model + 搜索/清除/焦点事件 | 交互 | 5–7 |
| [j-steps](components/j-steps/README.md) | 步骤条，水平/垂直 + 状态覆盖 | 数据 | 2+n |
| [j-swipe-action](components/j-swipe-action/README.md) | 左滑操作，手势跟手 + 单向滑行落位 | 手势 | 2+n |
| [j-empty](components/j-empty/README.md) | 空状态插图/文案/操作区 | 静态 | 3–4 |
| [j-skeleton](components/j-skeleton/README.md) | 骨架屏，单循环微光，可插槽替换真实内容 | 数据 | 2+n |
| [j-tabs](components/j-tabs/README.md) | 标签页，下划线/胶囊两态，指示器滑移 | 交互 | 2+n |
| [j-divider](components/j-divider/README.md) | 分割线，水平/垂直 + 文字 | 静态 | 1–3 |
| [j-read-more](components/j-read-more/README.md) | 展开收起，v-model 控制 | 交互 | 2–4 |
| [j-count-down](components/j-count-down/README.md) | 倒计时，自校正整秒，start/pause/reset | 数据 | 1 |

查询更多约定见项目根 `docs/JUI-STAGE4-ENGINEERING.md`（工程契约）与 `docs/JUI-MOTION-SPEC.md`（动效语言 v2）。

## 平台与限制

- 目标平台：App（Android/iOS/鸿蒙）、Web、微信小程序为首批验证目标；其他小程序平台未验证。
- 本版本为 P0 实现，**尚未完成真机五端编译回归**。工程源码按官方文档核对编写，示例工程位于项目根，可直接用 HBuilderX 打开验证。
- 鸿蒙 Vapor 下 `flatten: true` 元素不支持动画，动画元素均保持非拍平。
- `dashed` 等少量预留属性在对应组件 README 中明确标注，未标注的均以源码为准。

## 目录

```text
uni_modules/jui/
├─ package.json
├─ index.uts                  # 全局安装入口
├─ motion.uts                 # 动效语言 v2
├─ composables/use-jui-config.uts
├─ styles/tokens.css
├─ templates/j-component.uvue.tpl
└─ components/j-xxx/j-xxx.uvue + README.md
```

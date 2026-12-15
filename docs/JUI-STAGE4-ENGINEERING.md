# JUI 阶段 4：工程结构与契约 v1.0

> 目标：同一套组件源码同时满足「全局安装」与「按需安装」，并且符合 uni-app x Vapor + Vue3 的组合式规则。
> 配套骨架：`uni_modules/jui/`（package.json、index.uts、composables、templates）。

---

## 1. 设计结论

1. **组件源码唯一**：`uni_modules/jui/components/j-xxx/j-xxx.uvue` 是唯一实现，全局安装与按需安装只是两条消费路径。
2. **按需安装为默认路径**：通过 easycom 自定义规则把 `j-*` 映射到组件文件；模板用到哪个组件，就编译哪个组件。
3. **全局安装只做配置**：`app.use(JUI)` 不注册全部组件，只注入全局配置（前缀、主题等）并暴露 `$jui`；样式令牌仍在 `App.vue` 引入一次。
4. **样式令牌单次注入**：`styles/tokens.css` 由宿主项目全局引入，组件内只消费 `var(--jui-*)`，不在每个组件里重复 `@import`。
5. **发布双通道同源**：DCloud 插件市场分发 `uni_modules/jui/` 目录；npm 分发同一目录的镜像，版本号严格一致。

---

## 2. 目录结构

```text
uni_modules/jui/
├─ package.json                  # uni_modules 清单 + easycom 规则
├─ index.uts                     # 全局安装入口：export default { install }
├─ motion.uts                    # 动效语言 v2 统一封装（关键帧/曲线/时长）
├─ readme.md                     # 插件市场说明
├─ composables/
│  └─ use-jui-config.uts         # 全局配置读写
├─ styles/
│  └─ tokens.css                 # 从项目根 styles/tokens.css 同步
├─ templates/
│  └─ j-component.uvue.tpl       # 新组件模板（开发期文件，不发布）
├─ components/
│  ├─ j-card/j-card.uvue
│  ├─ j-search-bar/j-search-bar.uvue
│  ├─ j-steps/j-steps.uvue
│  ├─ j-swipe-action/j-swipe-action.uvue
│  ├─ j-empty/j-empty.uvue
│  ├─ j-skeleton/j-skeleton.uvue
│  ├─ j-tabs/j-tabs.uvue
│  ├─ j-divider/j-divider.uvue
│  ├─ j-read-more/j-read-more.uvue
│  └─ j-count-down/j-count-down.uvue
└─ docs/                         # 组件 README（可选随包发布）
```

项目根：

```text
E:/WorkBuddy/JUI/
├─ docs/                         # 设计/规范文档
├─ styles/tokens.css             # 令牌源文件（开发期）
└─ uni_modules/jui/              # 可导入的插件包
```

---

## 3. 按需安装（默认）

### 3.1 规则

在 `pages.json` 中声明（若插件 `package.json` 的 easycom 字段未被宿主识别，则用此兜底）：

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

### 3.2 使用

```html
<template>
  <j-card title="订单概览" subtitle="今日 12 笔">
    <text>...</text>
  </j-card>
</template>
```

无需 `import`，无需 `app.use`。未被引用的 `j-*` 组件不进入编译产物。

### 3.3 手动按需（特殊场景）

需要显式控制实例或做二次封装时：

```ts
import JCard from '@/uni_modules/jui/components/j-card/j-card.uvue'
```

然后在当前组件中局部注册/使用。手动导入与 easycom 不冲突。

---

## 4. 全局安装

### 4.1 入口文件

`uni_modules/jui/index.uts`：

```ts
import { setJuiConfig, getJuiConfig } from './composables/use-jui-config'

export interface JuiInstallOptions {
  prefix?: string
  theme?: 'light' | 'dark'
  motion?: 'full' | 'reduced' | 'none'
}

export default {
  install(app: any, options: JuiInstallOptions = {}) {
    setJuiConfig(options)
    // 蒸汽模式不支持 app.config.globalProperties；改用 provide + 组合式函数
    const config = getJuiConfig()
    if (typeof app.provide === 'function') {
      app.provide('jui', config)
    }
  }
}
```

### 4.2 宿主入口

`main.uts` / `main.ts`：

```ts
import JUI from '@/uni_modules/jui'
import { createSSRApp } from 'vue'
import App from './App.uvue'

export function createApp() {
  const app = createSSRApp(App)
  app.use(JUI, { prefix: 'j', theme: 'light' })
  return { app }
}
```

`App.vue` / `App.uvue` 中引入令牌（两种安装方式都必须做一次）：

```css
@import "@/uni_modules/jui/styles/tokens.css";
```

> 注意：不要在每个组件里 `@import` 令牌文件，否则会重复注入 CSS 变量并拖慢编译。

### 4.3 全局配置的作用域

- `prefix`：保留字段，当前版本固定 `j`，用于未来多前缀共存。
- `theme`：写入全局配置；实际换肤仍通过页面根 class `.jui-theme-dark` 或覆盖 `page` 变量完成。
- `motion`：`full` / `reduced` / `none`，控制全库动效档位。
- 组件内部通过 `useJuiConfig()` 读取配置；组件不得直接写全局对象。蒸汽模式不支持 `app.config.globalProperties`，因此 `$jui` 不挂载，宿主可用 `inject('jui')` 或 `getJuiConfig()` 取同一份配置。

---

## 5. 单组件文件模板

`templates/j-component.uvue.tpl` 规定所有组件的写法骨架：

```html
<template>
  <view class="jui-xxx-root">
    <!-- 内部节点：优先 flatten；文字必须写在 text 上 -->
  </view>
</template>

<script setup lang="uts">
import { useJuiConfig } from '../../composables/use-jui-config'

defineOptions({
  styleIsolation: 'isolated',
  externalClasses: ['jui-xxx-body']
})

const props = withDefaults(defineProps<{
  // 只定义语义 prop，不定义 color/fontSize/radius/margin
}>(), {
  // 默认值
})

const emit = defineEmits<{
  (e: 'change', value: string): void
}>()

const config = useJuiConfig()

function doSomething() {
  emit('change', '')
}

defineExpose({
  doSomething
})
</script>

<style>
.jui-xxx-root {
  /* 所有值必须带字面量兜底 */
  color: var(--jui-color-text, #1F2430);
  font-size: var(--jui-font-size-md, 14px);
  border-radius: var(--jui-radius-lg, 12px);
}
</style>
```

模板约束：

- 单根节点，`class` / `style` 可透传。
- 正确使用 `flatten`、`UNIElement`、手势清理。
- 样式中不出现裸色值（除 `var()` 兜底值）。
- 不出现中文文案字面量。

---

## 6. 命名与文件规则

| 对象 | 规则 | 示例 |
|---|---|---|
| 组件目录 | `j-<kebab-name>` | `j-search-bar` |
| 组件文件 | 与目录同名 `.uvue` | `j-search-bar.uvue` |
| easycom 前缀 | `^j-(.*)` | `j-card` → `components/j-card/j-card.uvue` |
| CSS 变量 | `--jui-<category>-<role>` | `--jui-color-primary` |
| externalClass | `jui-<component>-<part>` | `jui-card-header` |
| 事件 | 小写 kebab / `update:modelValue` | `itemClick`、`update:modelValue` |
| 方法 | camelCase | `scrollTo`、`reset` |

---

## 7. 双通道发布

| 通道 | 产物 | 版本来源 | 备注 |
|---|---|---|---|
| DCloud 插件市场 | `uni_modules/jui/` 整个目录 | `uni_modules/jui/package.json` | 需附 readme、示例工程 |
| npm | 同一目录镜像 | 根 `package.json` | 与插件市场版本号严格一致 |

发布前检查：

1. 两个 `package.json` 版本号一致。
2. `styles/tokens.css` 与项目根 `styles/tokens.css` 内容一致。
3. 所有组件 README 的 props/events/externalClass 与阶段 2 规范一致。
4. easycom 规则在 HBuilderX 导入与 npm 安装两种方式下均验证通过。
5. 全局安装 `app.use(JUI)` 与按需安装各跑一遍五端冒烟。

---

## 8. 验收清单

- [ ] 只配置 easycom，不调用 `app.use`，10 个 P0 组件均可直接使用。
- [ ] 调用 `app.use(JUI, {...})` 后，`getJuiConfig()` 与 `inject('jui')` 读到同一份配置且不依赖 `globalProperties`。
- [ ] 不在 App.vue 引入令牌时，组件使用兜底色仍可正常渲染（不白屏）。
- [ ] 组件内无重复 `@import tokens.css`。
- [ ] 新组件能从模板复制生成，且满足阶段 2 的 12 条通用契约。
- [ ] npm 与插件市场版本号一致。

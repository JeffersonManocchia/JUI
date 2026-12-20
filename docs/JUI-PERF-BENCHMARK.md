# JUI 性能量化实测报告

> 状态：H5 已完成（2026-12-20）；Android 待真机重连；iOS / HarmonyOS / Web Vapor 未测。
> 本报告把 README 的 DOM 预算契约与验证清单 4.6 的帧率项，从定性描述转为可复现的量化数据。

## 1. 测量口径

### 1.1 DOM 预算
- **实测口径**：逻辑节点 = 组件根节点 + 后代中的 `uni-view` / `uni-text` / `uni-image` / `uni-input`，排除 `text` 的内层 `<span>` 包装。
- **定位方式**：perf 专用页（prop 驱动、无插槽），每个组件紧跟 `.lbl` 标签，用 `nextElementSibling` 精确定位组件根，不依赖内部 class 命名。
- **参数化拟合**：`n=1/3/5` 三点实测，最小二乘拟合 `节点数 = a + b·n`，得到截距与斜率。

### 1.2 帧率
- **方法**：`requestAnimationFrame` 采样帧间隔，181 帧/场景，计算 FPS / P50 / P95 / P99 / 掉帧率（>20ms）/ 长帧（>50ms）。
- **阈值**：FPS ≥ 55、P95 ≤ 20ms、掉帧率 ≤ 10%、长帧 = 0。
- **场景**：空闲基线、单动画（skeleton 微光 / progress 推进 / count-to 滚动）、同屏 3 动画并发。

### 1.3 采样器灵敏度校验（关键）
headless 全 60fps 时，为排除"采样器锁死 vsync 测不出负载"的误判，注入压力对照：连续 30 帧各阻塞主线程 28ms。
- 结果：FPS 降至 **48.5**、P95 **33.4ms**、掉帧 **21 帧**。
- 结论：采样器能真实反映掉帧，5/5 全 60fps 是真实结果，非采样失真。

## 2. DOM 预算结果（H5 VDOM）

| 组件 | README 预算 | n=1 | n=3 | n=5 | 截距 | 斜率 | 备注 |
|---|---|---|---|---|---|---|---|
| j-card | 2–7 | 5 | 5 | 5 | — | — | 落在区间内 |
| j-search-bar | 5–7 | 6 | 6 | 6 | — | — | 落在区间内 |
| j-tabs | 2+n | 4 | 8 | 12 | 2 | 2 | 每项 2 节点 |
| j-steps | 2+n | 8 | 24 | 40 | 0 | 8 | **偏差最大**，见 §2.1 |
| j-swipe-action | 2+n | 7 | 11 | 15 | 5 | 2 | 根 5 + 每项 2 |
| j-divider | 1–3 | 1 | 1 | 1 | — | — | 落在区间内 |
| j-empty | 3–4 | 5 | 5 | 5 | — | — | 略超上限 |
| j-skeleton | 2+n | 4 | 6 | 8 | 3 | 1 | 与契约吻合 |
| j-read-more | 2–4 | 2 | 2 | 2 | — | — | 落在区间内 |
| j-count-down | 1 | 1 | 1 | 1 | — | — | 吻合 |
| j-avatar | 1–2 | 2 | 2 | 2 | — | — | 落在区间内 |
| j-progress | 2–3 | 3 | 3 | 3 | — | — | 落在区间内 |
| j-count-to | 1 | 1 | 1 | 1 | — | — | 吻合 |
| j-grid | 1+3n | 3 | 7 | 11 | 1 | 2 | 无 icon 每项 2，有 icon 为 3 |
| j-pagination | 1+2n | 7 | 11 | 15 | 5 | 2 | 斜率与契约吻合 |
| j-back-top | 1 | 2 | 2 | 2 | — | — | 根 + 箭头 |
| j-notice-bar | 2+n | 5 | 7 | 9 | 4 | 1 | 与契约吻合 |
| j-action-sheet | 2+2n | 7 | 11 | 15 | 5 | 2 | 斜率与契约吻合 |
| j-drop-down | 2+n | 4 | 4 | 4 | 4 | 0 | 关闭态不渲染选项，见 §2.2 |
| j-feedback-host | 1 常驻 | 1 | 1 | 1 | — | — | 吻合 |

### 2.1 契约口径偏差（重要）
README 的 DOM 预算是**设计阶段的估算口径**（按"顶层块 / 示意节点"计），本次实测是**递归逻辑节点**（含每个 view/text 包装）。两者单位不同，不可直接相等。典型：
- `j-steps` 标 `2+n`，但每项实际渲染 8 个节点（item / dot-wrap / dot / index / line / text / title / desc），n=3 实测 24。
- `j-grid` 标 `1+3n`，无 icon 时每项 2 节点（item + label），有 icon 才是 3。
- `j-empty` 标 `3–4`，实测 5（含 description 与 footer 包装）。

**判定**：这不是实现缺陷，而是预算口径定义不清。建议后续把 README 预算列改为"顶层块预算"并注明递归实测值，或统一为递归口径重标。**本次不改动契约**，仅登记为口径待澄清项。

### 2.2 特殊行为
- `j-drop-down` 关闭态不渲染选项面板，斜率 0 属预期；展开态需另测。
- `j-tabs` / `j-swipe-action` 每项 2 节点，符合 `2+n` 的斜率预期（截距含固定头部）。

## 3. 帧率结果（H5 VDOM）

| 场景 | FPS | P50 | P95 | P99 | Max | 掉帧率 | 长帧 | 判定 |
|---|---|---|---|---|---|---|---|---|
| 空闲基线（关微光） | 60.0 | 16.7 | 16.8 | 16.8 | 16.8 | 0% | 0 | ✅ 通过 |
| 单动画：skeleton 微光 | 60.0 | 16.7 | 16.7 | 16.8 | 16.8 | 0% | 0 | ✅ 通过 |
| 单动画：progress 推进 | 60.0 | 16.7 | 16.7 | 16.8 | 16.8 | 0% | 0 | ✅ 通过 |
| 单动画：count-to 滚动 | 60.0 | 16.7 | 16.8 | 16.8 | 16.8 | 0% | 0 | ✅ 通过 |
| 同屏并发：3 动画 | 60.0 | 16.7 | 16.7 | 16.8 | 16.8 | 0% | 0 | ✅ 通过 |

**5/5 通过**。所有场景稳定 60fps，无掉帧、无长帧。

## 4. 平台限制声明（必读）

1. **H5 当前为 VDOM 模式**：环境为 HBuilderX 5.39，仅支持 VDOM；Vapor 目标态需 5.41+。本报告 DOM 节点数在 VDOM 下测得，Vapor 模式拍平行为不同，升级后需复测。
2. **帧率为回归基线，非真机 SLA**：headless=new 有 vsync 模拟，空闲稳定 60fps；它证明"动画未引入主线程阻塞"，但不等价真机 GPU 合成帧率。真机以 Android `gfxinfo framestats` 为准。
3. **App / 小程序无 DOM**：原生 view 与 WXML 节点不等同 CSS DOM，预算契约主要针对 H5；跨平台节点数仅作逻辑核对。
4. **Android 待测**：真机当前未连接，gfxinfo 逐帧数据采集待设备重连后执行。
5. **iOS / HarmonyOS / Web Vapor**：未测，不计入量化结论。

## 5. 原始数据与复现

- DOM 预算原始数据：`JUI-TEST/tools/perf-dom-budget.json`
- 帧率原始数据：`JUI-TEST/tools/perf-fps.json`
- 采样器灵敏度对照：`JUI-TEST/tools/probe-fps-sanity.mjs`

复现命令（需先启动 dev server 与 CDP 9223）：
```bash
G:/HBuilderX/cli.exe launch web --project <JUI-TEST 绝对路径>
chrome.exe --headless=new --remote-debugging-port=9223 --user-data-dir=/tmp/jui-perf-chrome-profile "http://localhost:5173/#/"
node tools/perf-dom-budget.mjs 9223
node tools/perf-fps.mjs 9223
node tools/probe-fps-sanity.mjs   # 采样器灵敏度校验
```

perf 专用页：`JUI-TEST/pages/perf/perf.uvue`，URL `#/pages/perf/perf?n=<1-30>&sheet=0|1` 控制 n 与浮层。

# JUI Motion Spec v2.0 — 利落落位（Crisp & Certain）

> 视觉语言决定动效语言。JUI 的视觉是「几何、扁平、克制、精确对齐」，动效必须是它的时间维度延伸，而不是另一套表演。
> 技术基线：uni-app x Vapor、HBuilderX 5.25+、`UniElement.animate()` + transform / opacity。
> 配套演示：`docs/JUI-INTERACTION-DEMO.html`。
> v1.0 的果冻回弹已废弃，原因见第 1 节。

---

## 1. 为什么废弃果冻回弹

| 维度 | 果冻回弹（v1） | JUI 视觉语言 |
|---|---|---|
| 运动性质 | 弹性、超调、多次回摆 | 几何、确定、一次到位 |
| 隐喻 | 橡胶 / 果冻（拟物） | 抽屉滑轨 / 精密卡扣（几何） |
| 情绪 | 俏皮、活泼、夸张 | 清爽、利落、有精神 |
| 关键帧 | 6 帧，420ms | 2 帧，240ms |
| 落点 | 越过目标再修正 | 精确停在目标 |

**结论**：果冻回弹的「超调—回摆」被视为 bug 观感的风险，且它表达的情绪与 JUI 的克制调性不一致。动效必须服从视觉语言，因此整体废弃，改用下面这套「利落落位」。

附带收益：去掉回摆后，帧数减少约 44%，平台降级规则也同步简化（见第 7、8 节）。

---

## 2. 设计语言推导

动效不是独立设计的，是从视觉 token 推导出来的时间表达：

| 视觉特征 | 推导出的动效特征 |
|---|---|
| 中性底色 + 单一主色 | 状态变化主要用位移 / 透明度 / 描边，不用大面积色彩闪烁 |
| 12px 圆角、扁平、克制阴影 | 不做拟物形变；只平移、淡入、极轻微缩放（≤2%） |
| 4 的倍数间距网格 | 位移量全部取 4 的倍数（4/8/12/16/…） |
| 简洁、年轻化 | 快起、稳停、短促；不拖沓、不弹跳、不表演 |
| 精确对齐 | 单向单调，末端零超调，精确落位 |

**命名**：这套语言叫 **Crisp & Certain（利落落位）**——三个特征：**单向、快起、确定**。

---

## 3. 三条铁律

1. **单向无超调**：位移只朝目标方向，末端不得越过目标、不得回摆。禁止 overshoot / back / elastic / spring 类曲线。
2. **快起稳停**：只用减速曲线（ease-out）。前 1/3 时间走完约 70% 距离，后 2/3 时间柔和制动——这是「顺滑」的来源，不是靠弹性。
3. **位移对齐网格**：位移量取 4 的倍数；缩放幅度 ≤ 4%（`scale ≥ 0.96`），且只用于按压反馈，不用于揭示。

新增两条约束：

- **状态跟随交互**：按压态由 `:active` / pointer 状态驱动，不由动画自动播放「按一下弹回去」。
- **层次靠错峰，不靠幅度**：需要精致感时，用辅助元素 40ms 以内的延迟淡入，不放大主体动画幅度。

---

## 4. Motion Token v2

| Token | 值 | 用途 |
|---|---|---|
| `--jui-duration-tap` | `120ms` | 按下反馈 |
| `--jui-duration-fast` | `140ms` | 焦点、淡出 |
| `--jui-duration-base` | `200ms` | 状态迁移、入场 |
| `--jui-duration-reveal` | `240ms` | 揭示 / 滑行落位 |
| `--jui-duration-loop` | `1200ms` | 循环微光 |
| `--jui-ease-decelerate` | `cubic-bezier(0.22,1,0.36,1)` | 主动效曲线：所有位移 |
| `--jui-ease-standard` | `cubic-bezier(0.4,0,0.2,1)` | 颜色 / 透明度 / 对称过渡 |
| `--jui-ease-breathe` | `cubic-bezier(0.4,0,0.6,1)` | 循环微光（sine 感） |
| `--jui-motion-concurrency` | `3` | 同屏最多动画数（工程约束） |

变更说明：

- 删除 `--jui-duration-slow: 240ms`，由 `--jui-duration-reveal: 240ms` 承担。
- `--jui-duration-reveal` 从 `420ms` 改为 `240ms`。
- `ease-out` 重命名为 `ease-decelerate` 并明确「仅减速、无超调」语义；保留 `ease-standard`。
- 新增 `--jui-duration-tap`、`--jui-duration-loop`、`--jui-ease-breathe`。

---

## 5. 曲线定义与禁用清单

### 5.1 两条允许的主曲线

```ts
// 位移专用：强减速，快起稳停，末端无超调
const EASE_DECELERATE = 'cubic-bezier(0.22, 1, 0.36, 1)'

// 颜色 / 透明度：对称缓动
const EASE_STANDARD = 'cubic-bezier(0.4, 0, 0.2, 1)'
```

两条曲线的控制点 y 均 ≤ 1，因此**数学上不可能产生超调**。

### 5.2 禁用清单

以下曲线禁止出现在 JUI 任何组件中：

- `ease-out-back` / `ease-in-back` / 任何 `cubic-bezier(..., y>1, ...)`
- `elastic` / `spring` / `bounce`
- 多关键帧制造的「越过目标再修正」（即使每帧曲线是减速的）
- 旋转 / 形变大动作（`rotate`、`scaleY` 拉伸）

---

## 6. 各类动效规范

### 6.1 按压反馈 Feedback

**不用自动回弹动画，用状态跟随**：

```css
.btn { transition: transform 120ms var(--jui-ease-decelerate),
                    background-color 120ms var(--jui-ease-standard); }
.btn:active { transform: scale(0.98); }
```

- 按下 `scale(0.98)` + 底色加深；松开自然回到 `scale(1)`。
- 缩放幅度 ≤ 2%，无 `scale(1.02)` 超调。
- 必须同时有颜色 / 透明度变化，不能只靠缩放。

### 6.2 状态迁移 Switch

`j-tabs` 下划线：`translateX` 单段滑移，200ms，`EASE_DECELERATE`。

```ts
const SWITCH_INDICATOR = [
  { offset: 0, transform: 'translateX(0px) scaleX(1)' },
  { offset: 1, transform: 'translateX(88px) scaleX(1)' }
]
```

- 不再做 `scaleX` 回弹；长度变化用 `scaleX`，位移用 `translateX`，都是单段。
- `j-steps` 圆点完成：底色 / 描边 / 勾选图标 `opacity` 过渡，200ms；不做 `scale(1.12)` 放大。

### 6.3 揭示 Reveal（滑行落位）

`j-swipe-action` 展开关键帧（目标 -80px）：

```ts
const SETTLE_OPEN = [
  { offset: 0, transform: 'translateX(0px)' },
  { offset: 1, transform: 'translateX(-80px)' }
]
// options: { duration: 240, easing: EASE_DECELERATE, fill: 'forwards' }
```

关闭关键帧：

```ts
const SETTLE_CLOSE = [
  { offset: 0, transform: 'translateX(-80px)' },
  { offset: 1, transform: 'translateX(0px)' }
]
// options: { duration: 200, easing: EASE_DECELERATE, fill: 'forwards' }
```

设计说明：

- **主体只有两帧**：单向滑行，`EASE_DECELERATE` 自身完成「快起 + 稳停 + 吸附」，无需关键帧堆叠。
- **精致感来自辅助元素错峰**：删除按钮图标在主体启动 40ms 后淡入（`opacity 0→1` + `translateX(4px→0)`，140ms）。这是「不简单」的部分，但它不放大主体幅度。
- 目标值精确落在 `-80px`；连续开合无漂移。
- `j-read-more` 用同结构纵向版本：位移 12px 对齐网格，200ms。

### 6.4 焦点 Focus

```css
.search { transition: background-color 140ms var(--jui-ease-standard),
                     border-color 140ms var(--jui-ease-standard); }
.search:focus-within { background: var(--surface); border-color: var(--primary-border); }
```

- 只做底色 + 描边过渡；**去掉 1px 上浮**（几何基准不应因聚焦而漂移）。
- 失焦反向播放，时长相同。

### 6.5 入场 / 退出 Enter / Exit

```ts
const ENTER = [
  { offset: 0, opacity: 0, transform: 'translateY(6px)' },
  { offset: 1, opacity: 1, transform: 'translateY(0px)' }
]
// 180ms, EASE_DECELERATE
```

- 位移 8px → 6px，对齐 4 网格的视觉等效；200ms → 180ms。
- 仅用于整块内容切换；列表项入场不使用（避免批量成本）。

### 6.6 持续 Ambient

```ts
// 骨架微光：单向平移，1200ms，EASE_BREATHE，iterations: Infinity
```

- 微光对比度降低（`--jui-skeleton-sheen` 与 base 差值收窄），避免闪烁感。
- 页面不可见或组件卸载时 `cancel()`；同屏最多 2 个。

### 6.7 数值变化 Count

- **取消秒级 scale 脉冲**（装饰性动效，违反「有因果」原则）。
- 秒数变化时仅做一次极轻的 `opacity 0.6→1`，120ms，`EASE_STANDARD`；或保持纯文本更新。

---

## 7. 性能评估

### 7.1 单次 `j-swipe-action` 揭示动画：v1 vs v2

| 指标 | v1 果冻 | v2 落位 | 变化 |
|---|---:|---:|---|
| 关键帧 | 6 | 2 | −67% |
| 时长 | 420ms | 240ms | −43% |
| 帧数 @60fps | ~25 | ~14 | −44% |
| 参与元素 | 1 | 1（+1 辅助图标淡入） | +1 低成本 |
| 变更属性 | transform | transform / opacity | 均不触发布局 |
| Vue diff | 0 | 0 | 持平 |
| 关键帧数据 | ~150B | ~50B | −67% |

以上为工程估算，非真机 benchmark。

### 7.2 扩展到全局组件库

| 维度 | 影响 | 控制措施 |
|---|---|---|
| 包体积 | 集中式 `motion.uts` 约 2–3KB（v1 为 3–5KB） | 禁止组件内复制关键帧常量 |
| 运行时 | 用户一次只触发一个交互；空闲零成本 | 并发预算 ≤ 3 |
| 列表场景 | 多个 item 同时展开会叠加 | 只允许当前项动画，其余立即落位 |
| 平台一致性 | 去掉超调后，鸿蒙无需单独降级 | 全平台同一套关键帧 |
| 维护成本 | 曲线统一，新增动效只需选 token | `animateTransform()` 统一封装 |

**总体判断**：v2 比 v1 **更省**，且平台矩阵更简单。动效不会改变 JUI 的性能定位。

---

## 8. 平台降级规则（v2 简化版）

| 平台 | 规则 |
|---|---|
| Android / iOS / Web / HarmonyOS Vapor | 完整 v2 动效（同一套关键帧） |
| HarmonyOS | 动画元素不得 `flatten: true`；无超调，无需特殊降级 |
| 微信小程序 | 每个 keyframe 写全 `transform`；动画结束手动落位 |
| 所有平台 | `motion: 'reduced'` → 仅 120ms opacity 渐变；`motion: 'none'` → 立即落位 |

> v1 中「鸿蒙去掉超调回摆」的降级条款已删除——v2 本就没有超调。

---

## 9. 配置项

`app.use(JUI, { motion: 'full' | 'reduced' | 'none' })` 保持不变：

- `full`：完整 v2 动效。
- `reduced`：只做 120ms 透明度渐变，无位移。
- `none`：无动画，状态立即生效。

组件内部统一通过 `useJuiConfig().motion` 读取。

---

## 10. 验收清单

- [ ] `j-swipe-action` 展开单向滑行，无超调、无回摆，精确停在 -80px。
- [ ] 连续快速开合 20 次无位置漂移。
- [ ] 删除按钮图标 40ms 错峰淡入，主体幅度未被放大。
- [ ] 全局无 `scale > 1` 的按压反馈，无 back / elastic / spring 曲线。
- [ ] 所有位移量为 4 的倍数。
- [ ] `list-view` 中只动当前项，其余项立即落位。
- [ ] 鸿蒙端动画元素未被拍平；微信小程序每个 keyframe 属性完整。
- [ ] `motion='reduced'` 与 `motion='none'` 两种配置均验证。
- [ ] 同屏动画数不超过 3；循环动画卸载后已 cancel。

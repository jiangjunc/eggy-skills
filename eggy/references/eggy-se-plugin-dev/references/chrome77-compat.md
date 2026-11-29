# Chrome 77 兼容性速查

UGC 插件运行环境：**Chrome 77.0.3865.129**（PyQt5 v5.14.2 QtWebEngine）

User-Agent: `Mozilla/5.0 (Windows NT 6.2; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) QtWebEngine/5.14.2 Chrome/77.0.3865.129 Safari/537.36`

---

## JavaScript 不支持特性

| 不支持特性 | 引入版本 | 替代方案 |
|-----------|---------|---------|
| 可选链 `?.` | Chrome 80 | `&&` 短路或 `if` 逐层判空 |
| 空值合并 `??` | Chrome 80 | `\|\|` 或三元运算符 `x !== null && x !== undefined ? x : default` |
| `Promise.allSettled` | Chrome 76+ (部分) | `Promise.all` + 每个 promise 包 `.catch` |
| `globalThis` | Chrome 71+ (部分) | 浏览器环境用 `window` |
| `String.prototype.replaceAll` | Chrome 85 | `str.split(search).join(replace)` 或 `str.replace(new RegExp(pattern, 'g'), replace)` |
| `Array.prototype.at()` | Chrome 92 | `arr[arr.length - n]`（负索引）或直接 `arr[i]` |
| `structuredClone` | Chrome 98 | `JSON.parse(JSON.stringify(obj))`（无循环引用、Date、RegExp 时） |
| `import()` 动态导入 | Chrome 63+ ✅ | 可用，但建议直接 `<script>` 引入 |
| `async`/`await` | Chrome 55+ ✅ | 语法可用；WebChannel RPC 默认不是 Promise，只有明确标注 thenable/Promise 的接口可 await |
| 可选 catch 绑定 `catch {}` | Chrome 66+ ✅ | 可用 |

### 替代代码示例

```javascript
// ❌ 可选链
var name = user?.profile?.name;

// ✅ 替代
var name = user && user.profile ? user.profile.name : undefined;

// ❌ 空值合并
var value = input ?? 'default';

// ✅ 替代（注意：|| 会把 0、'' 也视为 falsy）
var value = input || 'default';
// 或严格替代
var value = (input !== null && input !== undefined) ? input : 'default';

// ❌ replaceAll
var text = str.replaceAll('-', '_');

// ✅ 替代
var text = str.split('-').join('_');

// ❌ Array.at()
var last = arr.at(-1);

// ✅ 替代
var last = arr[arr.length - 1];
```

---

## HTML 不支持特性

| 不支持特性 | 引入版本 | 替代方案 |
|-----------|---------|---------|
| `inert` 属性 | Chrome 102 | JS 手动禁用交互（`pointer-events: none` + `tabindex="-1"`） |
| `popover` 属性 | Chrome 114 | JS + CSS 自行实现弹出层 |

---

## CSS 不支持特性

| 不支持特性 | 引入版本 | 替代方案 |
|-----------|---------|---------|
| `gap`（Flexbox） | Chrome 84 | 子元素 `margin` 代替 |
| `clamp()` | Chrome 79 | `min-width`/`max-width` + `width` 组合 |
| `:is()` | Chrome 88 | 展开为多个独立选择器 |
| `:where()` | Chrome 88 | 展开为多个独立选择器 |
| `:has()` | Chrome 105 | JS 动态添加 class |
| `aspect-ratio` | Chrome 88 | `padding-top` 百分比技巧 |
| Container Queries | Chrome 105 | Media Queries + JS 监听尺寸变化 |
| CSS Nesting | Chrome 120 | 平铺书写或使用 SASS/LESS 预处理器 |
| `@property` | Chrome 85 | CSS 变量 `var()` + JS 动态控制 |
| `accent-color` | Chrome 93 | 自定义控件样式覆盖（`-webkit-appearance: none`） |

### CSS 替代代码示例

```css
/* ❌ Flex gap */
.container {
    display: flex;
    gap: 10px;
}

/* ✅ 替代 */
.container {
    display: -webkit-flex;
    display: flex;
}
.container > * {
    margin-right: 10px;
}
.container > *:last-child {
    margin-right: 0;
}

/* ❌ clamp() */
.element {
    width: clamp(200px, 50%, 800px);
}

/* ✅ 替代 */
.element {
    width: 50%;
    min-width: 200px;
    max-width: 800px;
}

/* ❌ aspect-ratio */
.square {
    aspect-ratio: 1;
}

/* ✅ 替代（padding-top 百分比技巧） */
.square {
    position: relative;
    width: 100%;
    padding-top: 100%; /* 1:1 */
}
.square > .content {
    position: absolute;
    top: 0; left: 0; right: 0; bottom: 0;
}
```

> 💡 **建议**：使用 `-webkit-` 前缀确保兼容性，如 `display: -webkit-flex;`

---

## Web API 不支持特性

| 不支持 API | 引入版本 | 替代方案 |
|-----------|---------|---------|
| FileSystem Access API | Chrome 86 | 通过 WebChannel 调用后端 Python 进行文件操作 |
| Navigation API | Chrome 102 | 使用 `navigateTo()` 后端方法切换页面 |
| Screen Wake Lock API | Chrome 84 | 不适用于编辑器插件场景 |
| Trusted Types | Chrome 83 | 不适用 |

---

## 构建工具建议

如需使用现代 JS/CSS 语法开发后降级输出，推荐以下工具链：

### JavaScript 降级

- **Babel** + **core-js 3** 进行语法转换和 polyfill 注入
- `.babelrc` 配置目标为 Chrome 77：
  ```json
  {
    "presets": [
      ["@babel/preset-env", {
        "targets": { "chrome": "77" },
        "useBuiltIns": "usage",
        "corejs": 3
      }]
    ]
  }
  ```

### CSS 兼容

- **PostCSS** + **Autoprefixer** 处理 CSS 前缀
- `browserslist` 配置：`"chrome >= 77"`

### 兼容性核查

- [MDN 兼容性表格](https://developer.mozilla.org/zh-CN/)
- [Can I Use](https://caniuse.com/)
- 逐项核查 API 支持情况后再使用

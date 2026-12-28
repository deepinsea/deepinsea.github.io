# insnow 主题编写博客指南

本文档面向 `deepinsea.github.io` 项目，结合 [insnow 主题食用指南](https://xmizore.github.io/article/insnow%E4%B8%BB%E9%A2%98%E9%A3%9F%E7%94%A8%E6%8C%87%E5%8D%97/) 与当前集成后的主题源码整理，涵盖目录结构、启动与部署、配置、写作规范、主题功能及常见问题。

---

## 1. 项目结构与运行机制

需要区分**框架源码**与**博客站点**两层目录：

| 路径 | 作用 |
| --- | --- |
| 项目根目录 | Hexo 8.1.2 框架源码（对应 GitHub `main` 分支），并存放 `startup.cmd`、`manage.cmd` 与本指南 |
| `blog/` | **实际博客站点**，所有写作、配置、构建与部署均在此目录执行 |
| `blog/_config.yml` | 站点全局配置（标题、URL、主题、高亮、RSS、部署） |
| `blog/themes/insnow/` | 已集成的 insnow 主题（含 `layout/`、`source/`、`_config.yml`） |
| `blog/source/_posts/` | 博客文章（Markdown） |
| `blog/source/<page>/index.md` | 独立页面（分类、标签、关于、收藏、留言） |
| `blog/public/` | 生成的静态站点（由 `hexo generate` 输出，不纳入版本控制） |

> 说明：`startup.cmd` 与 `manage.cmd` 均通过 `%~dp0` 定位脚本所在目录，再进入 `blog/` 执行命令，因此在任意工作目录下双击均可正常运行。

---

## 2. 快速开始

### 2.1 一键启动本地预览

双击项目根目录的 **`startup.cmd`**：

1. 检查 Node.js 与依赖（`node_modules` 缺失时自动执行 `yarn install`）；
2. 在 `blog/` 下启动 `hexo server`，监听 `127.0.0.1:4000`；
3. 等待端口就绪后自动调用系统默认浏览器打开 `http://127.0.0.1:4000/`；
4. 窗口常驻显示运行日志，关闭窗口或按 `Ctrl+C` 即停止服务。

修改文章后刷新浏览器即可看到更新（本地服务会监听文件变化）。

### 2.2 GitHub Actions 自动部署（推荐）

工作流文件：`.github/workflows/deploy-pages.yml`。当 `blog/**` 或该工作流文件推送到 `main` 分支时自动触发，也可在 Actions 页面手动触发 `workflow_dispatch`。

流程基于当前目录结构：在 `blog/` 下使用 Node.js 22 与 `yarn install --frozen-lockfile` 安装依赖 → `yarn clean && yarn build` 生成静态站点 → 写入 `.nojekyll` → 由 GitHub 官方 `actions/deploy-pages` 发布。

**启用前需在 GitHub 仓库 Settings → Pages → Build and deployment 中，将 Source 设为 `GitHub Actions`**（一次性设置）。之后提交文章并推送到 `main`，等待约 1–2 分钟即可在线看到更新，无需本地安装 Git 凭据，也无需维护 `gh-pages` 分支。

### 2.3 本地一键构建与发布部署（备选）

双击项目根目录的 **`manage.cmd`**，按顺序执行：

```powershell
hexo clean      → 清理 public/ 与 db.json
hexo generate   → 生成静态页面到 blog/public/
hexo deploy     → 通过 hexo-deployer-git 推送到 gh-pages 分支
```

此方式将静态站点推送到 `gh-pages` 分支，仅在 Pages 源设为 `Deploy from a branch`（`gh-pages` / `(root)`）时生效；需本地已配置 Git HTTPS 凭据（或改用 SSH 并修改 `blog/_config.yml` 的 `deploy.repo`）。若已切换为 GitHub Actions 源，请直接使用 2.2 的自动部署。

### 2.4 常用手动命令

以下命令均在 `blog/` 目录下执行：

```bash
hexo new post "文章标题"      # 新建文章
hexo new draft "草稿标题"     # 新建草稿
hexo server                   # 本地预览（默认 4000 端口）
hexo clean                    # 清理生成结果
hexo generate                 # 生成静态站点（可简写 hexo g）
hexo deploy                   # 部署（可简写 hexo d）
```

---

## 3. 配置文件详解

### 3.1 站点配置：`blog/_config.yml`

当前已完成的关键配置如下：

```yaml
# Site
title: deepinsea's Blog
subtitle: 记录、思考与分享
description: deepinsea 的个人博客
author: deepinsea
language: zh-CN
timezone: Asia/Shanghai

# URL
url: https://deepinsea.github.io
permalink: :year/:month/:day/:title/

# 代码高亮（insnow 使用 Prism.js）
syntax_highlighter: prismjs
prismjs:
  enable: true
  preprocess: false
  line_number: true
  tab_replace: ''

# 主题
theme: insnow

# RSS（hexo-generator-feed 生成 /atom.xml）
feed:
  type: atom
  path: atom.xml
  limit: 20

# 部署
deploy:
  type: git
  repo: https://github.com/deepinsea/deepinsea.github.io.git
  branch: gh-pages
```

| 配置项 | 作用与注意事项 |
| --- | --- |
| `title` / `subtitle` / `description` | 直接显示在首页标题、副标题与简介处（`layout/index.ejs`），`description` 支持 HTML |
| `author` | 显示在页脚版权行 |
| `url` | 必须与实际访问地址一致，用于生成 `atom.xml` 与绝对链接 |
| `syntax_highlighter: prismjs` + `prismjs.*` | 与主题 `head.ejs` 中引入的 Prism CDN 配套，保证代码块语法高亮与行号正常 |
| `theme: insnow` | 启用 insnow 主题；运行中切换主题前建议先 `hexo clean` |
| `deploy` | 使用 `hexo-deployer-git` 推送 `public/` 到指定分支 |

### 3.2 主题配置：`blog/themes/insnow/_config.yml`

```yaml
footer:
  github: https://github.com/deepinsea
  wechat: ''          # 微信二维码图片地址，留空则隐藏图标
  mail: ''            # 例如 mailto:you@example.com，留空则隐藏图标
  rss: /atom.xml
  beian: ''           # 备案号，例如 粤ICP备xxxxxxxx号；留空则不显示

mastodon: ''          # 可选：填写 Mastodon 个人主页后输出 <link rel="me">

o3o:
  enable: false       # 留言组件默认关闭
  key: ''
  api: ''

collection:
  - title: Hexo 官方文档
    link: https://hexo.io/zh-cn/docs/
    author: Hexo
    site: https://hexo.io/
  - title: insnow 主题食用指南
    link: https://xmizore.github.io/article/insnow%E4%B8%BB%E9%A2%98%E9%A3%9F%E7%94%A8%E6%8C%87%E5%8D%97/
    author: Mizore
    site: https://xmizore.github.io/
```

- **收藏列表**：`collection` 中每一项的 `title` 为文章标题，`link` 为跳转地址，`author` 与 `site` 为来源作者及站点链接，显示在 `/collection` 页面。可任意增删条目；清空时写作 `collection: []`。
- **页脚图标**：`footer` 中任意一个字段留空，对应图标即隐藏；`beian` 留空时不显示备案信息。
- **留言板**：原主题硬编码了作者的 o3o 服务，集成时已改为可通过 `o3o.enable` 开关。默认关闭，避免文章页加载第三方私人服务；如需启用，请自行部署 o3o 服务并填写 `key` 与 `api`。

---

## 4. 编写博客文章

### 4.1 新建文章

```bash
cd blog
hexo new post "我的第一篇文章"
```

生成 `blog/source/_posts/我的第一篇文章.md`。也可直接在该目录手动创建 `.md` 文件。

### 4.2 Front-matter 规范

文章开头必须使用 YAML Front-matter，以 `---` 包裹：

```markdown
---
title: 我的第一篇文章
date: 2026-12-28 10:00:00
updated: 2026-12-28 10:30:00
categories:
  - 技术笔记
tags:
  - Hexo
  - insnow
---

正文从这里开始。
```

常用字段说明：

| 字段 | 是否必需 | 说明 |
| --- | --- | --- |
| `title` | 推荐 | 文章标题；省略时 Hexo 会从文件名推断，主题文章页与浏览器标签页均读取此值 |
| `date` | 推荐 | 发布时间，主题显示为 `Posted at YYYY-MM-DD`，并决定归档与首页排序 |
| `updated` | 可选 | 更新时间；`blog/_config.yml` 中 `updated_option: 'mtime'` 表示未指定时取文件修改时间 |
| `tags` | 可选 | 标签列表，显示在文章标题下方并汇入 `/tags` 标签云 |
| `categories` | 可选 | 分类列表，汇入 `/categories` 分类页 |
| `layout` | 可选 | 默认 `post`；独立页面需显式指定，见第 5 节 |
| `comments` | 可选 | 主题当前未读取此字段（留言由 `o3o.enable` 全局控制） |
| `draft: true` | 可选 | 配合草稿功能使用，需 `hexo server --drafts` 才能预览 |

> **标签命名提示**：主题文章页将标签直接拼入 `/tags/<%= tag.name %>`，未做 URL 编码。建议标签使用不含空格与特殊符号的简短名称，以免生成失效链接。

### 4.3 正文写作与主题特性

**目录（TOC）**：主题文章页自动调用 `toc(page.content)` 生成目录，位于正文左侧，点击目录图标可展开/收起。使用标准 Markdown 标题（`##`、`###`）即可自动纳入目录。

**代码高亮**：`syntax_highlighter: prismjs` 已启用，主题通过 CDN 加载 Prism 1.17.1、Autoloader 与 Line Numbers 插件。编写代码块时**务必标注语言**，否则自动加载器无法匹配语法：

````markdown
```javascript
const greet = name => `Hello, ${name}!`;
console.log(greet('deepinsea'));
```
````

**表格**：主题在 `_partial/article.ejs` 中自动为 `<table>` 包裹横向滚动容器，宽表格在移动端可滑动查看。

**图片**：推荐将图片放入 `blog/source/images/` 后使用根路径引用：

```markdown
![图片描述](/images/example.png)
```

若需图片与文章同目录管理，可在 `blog/_config.yml` 中开启 `post_asset_folder: true`，再使用相对路径或图床。`relative_link` 保持 `false`，以兼容绝对路径导航。

**外部链接**：`external_link.enable: true`，站外链接默认在新标签页打开。

---

## 5. 独立页面管理

主题导航栏固定包含：首页 `/`、分类 `/categories`、标签 `/tags`、关于 `/about`、收藏 `/collection`、留言 `/board`。对应页面均已在 `blog/source/` 下创建，其 `layout` 值必须与主题 `layout/page.ejs` 的分支判断一致：

| 页面路径 | 创建命令（在 `blog/` 下） | Front-matter `layout` | 说明 |
| --- | --- | --- | --- |
| `source/categories/index.md` | `hexo new page categories` | `categories` | 分类列表，由 `list_categories()` 生成 |
| `source/tags/index.md` | `hexo new page tags` | `tags` | 标签云，由 `tagcloud()` 生成 |
| `source/about/index.md` | `hexo new page about` | `about` | 正文直接编辑该文件的 `---` 之后部分 |
| `source/collection/index.md` | `hexo new page collection` | `collection` | 读取主题 `_config.yml` 的 `collection` 列表 |
| `source/board/index.md` | `hexo new page board` | `board` | 留言页，依赖 `o3o.enable` |

关于页示例：

```markdown
---
title: 关于
layout: about
date: 2026-12-28 09:00:00
---

你好，我是 deepinsea。

这里是我的个人博客。
```

> **与官方教程的差异**：原教程写作 `hexo new page collections`（复数），但主题源码 `layout/page.ejs` 判断的是 `page.layout === 'collection'`（单数），且导航链接指向 `/collection`。本项目以源码为准统一使用 **`collection`（单数）**，否则收藏页将渲染为空白。

---

## 6. 主题功能与集成定制说明

insnow 是一款极简风格主题，核心特性包括：

- **明暗主题切换**：右上角表情按钮切换，状态持久化到 `localStorage`；
- **文章目录**：文章页自动生成可折叠 TOC；
- **Prism 语法高亮**：支持行号，配套 `material-light.css` / `material-dark.css` 双主题配色；
- **归档 / 分类 / 标签 / 收藏 / 留言**五种扩展页面；
- **RSS 订阅**：`hexo-generator-feed` 生成 `/atom.xml`，页脚含 RSS 图标；
- **响应式布局**：`source/css/adapt.styl` 适配移动端。

为适配本项目，在保留主题原有能力的前提下做了以下本地化调整：

1. `layout/_partial/footer.ejs`：备案号改由 `theme.footer.beian` 控制，图标按配置项是否为空条件渲染，年份动态取当前年；
2. `layout/_partial/head.ejs`：移除原作者 Mastodon 链接，改由 `theme.mastodon` 可选输出；
3. `layout/post.ejs`、`layout/board.ejs`：o3o 评论组件改由 `theme.o3o.enable` 控制，默认关闭；
4. `layout/collection.ejs`：修复模板末尾多余的 `</ul>` 闭合标签。

---

## 7. 常见问题排查

| 现象 | 原因与处理 |
| --- | --- |
| 代码块没有高亮 | 确认 `blog/_config.yml` 中 `syntax_highlighter: prismjs` 且代码块标注了语言（如 ```python）；CDN 加载需联网 |
| 收藏页空白 | 检查页面 Front-matter 是否为 `layout: collection`（单数），以及 `themes/insnow/_config.yml` 中 `collection` 是否为合法 YAML 列表 |
| 关于 / 分类 / 标签页 404 | 确认 `blog/source/<page>/index.md` 存在且 `layout` 与第 5 节一致；必要时执行 `hexo clean && hexo generate` |
| 部署报认证失败 | 确认 Git HTTPS 凭据或 SSH Key 已配置；也可先在 `blog/` 手动执行 `hexo deploy` 观察详细错误 |
| 部署后 GitHub Pages 仍显示旧内容 | 若使用 GitHub Actions，确认 Settings → Pages 的 Source 已设为 `GitHub Actions`，并在 Actions 页确认 `Deploy Hexo Blog to GitHub Pages` 运行成功；若使用 `manage.cmd`，确认 Pages 源为 `gh-pages` / `(root)`。等待 1–2 分钟后刷新 |
| 本地 4000 端口被占用 | 关闭占用 4000 端口的旧服务，或手动运行 `hexo server --port 4001` |
| 导航链接指向错误路径 | 主题导航使用根绝对路径（`/about` 等），适用于根域名部署；若要部署到子路径，需同步修改 `layout/_partial/header.ejs` 等模板 |

---

## 8. 参考来源

- insnow 主题食用指南（Mizore）：https://xmizore.github.io/article/insnow%E4%B8%BB%E9%A2%98%E9%A3%9F%E7%94%A8%E6%8C%87%E5%8D%97/
- hexo-theme-insnow 主题仓库：https://github.com/mizoreyo/hexo-theme-insnow
- Hexo 官方文档：https://hexo.io/zh-cn/docs/

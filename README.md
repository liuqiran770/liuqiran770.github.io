# 刘启然 · 个人主页

用 [Julia](https://julialang.org/) + [Franklin.jl](https://franklinjl.org/) 生成的静态个人主页，部署在 GitHub Pages。

## 本地预览

需要 Julia 1.10 以上。

```julia
julia> ]                     # 进入 pkg 模式
pkg> activate .              # 激活本项目
pkg> instantiate             # 安装 Franklin
pkg> <Backspace>             # 回到 Julia 模式
julia> using Franklin
julia> serve()               # 打开 http://localhost:8000 实时预览
```

改完内容按 `Ctrl+C` 停止即可；`serve()` 会自动重新构建。

## 构建

```julia
using Franklin
Franklin.optimize(prerender = false, minify = false)   # 输出到 __site/
```

`config.md` 里 `@def prepath = ""` 保持为空：站点是用户主页型 Pages，挂在域名根目录。若哪天换成项目型仓库，`prepath` 要改成仓库名，否则站内链接会 404。

## 目录结构

```
config.md              站点级变量（标题、作者等）
index.md               关于
study.md               学习
projects.md            项目
interests.md           兴趣
blog.md                Julia 笔记列表
posts/                 笔记正文，一篇一个 .md
utils.jl               自定义 hfun：{{hero}}、{{posthead}}、{{cards}}
_layout/               页面骨架：head / header / foot
_css/site.css          样式（暖白底、朱红点缀、深色页脚）
_css/hljs-theme.css    代码高亮配色
_libs/highlight/       highlight.js 与 Julia 语法包
.github/workflows/     推送 main 后自动构建并发布到 Pages
```

## 写一篇新笔记

1. 在 `posts/` 下新建 `my-note.md`，开头写：

   ```
   @def title = "标题"
   @def hascode = true
   @def showall = true
   @def post_date = "2026-12-30"
   @def post_sub = "一句话摘要"

   {{posthead}}
   ```

2. 代码块用带名字的围栏，构建时会被真实执行并输出结果：

   ````
   ```julia:demo
   println("你好")
   ```
   ````

3. 在 `utils.jl` 的 `POSTS` 里加一行，笔记列表页就会出现这张卡片。

## 部署

线上地址 <https://liuqiran770.github.io/>。

仓库是 `liuqiran770.github.io`（用户主页型 Pages），分两条分支：

- `main` 放源码（Markdown、`_layout`、`_css`、`utils.jl`）
- `gh-pages` 放构建产物 `__site`，GitHub Pages 从这条分支发布

改完内容后执行一条命令即可上线：

```powershell
.\publish.ps1 -Token ghp_xxxxxxxx
```

脚本会重新构建、把 `__site` 推到 `gh-pages`（带 `.nojekyll`，避免 Jekyll 处理），Pages 随后自动重新发布。

> 若想改成“push 到 main 就自动构建”，需要给 GitHub 令牌加上 `workflow` 权限，然后把 `.github/workflows/deploy.yml` 加回仓库，并在 Settings → Pages 里把 Source 切成 **GitHub Actions**。当前使用的令牌没有 `workflow` 权限，所以先走上面的脚本发布。

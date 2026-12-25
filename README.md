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

推送到 `main` 分支，GitHub Actions 自动构建并发布。首次使用需要在仓库 **Settings → Pages → Build and deployment → Source** 选择 **GitHub Actions**。

本项目发布在仓库 `liuqiran770.github.io`，是「用户主页型 Pages」，线上地址是 <https://liuqiran770.github.io/>。
这种仓库名要求站点就在域名根目录，所以 `config.md` 里 `@def prepath = ""` 保持为空；如果哪天改成别的仓库名（项目型 Pages），就要把 `prepath` 设成仓库名，否则站内链接会 404。

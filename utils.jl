### 这个文件由 Franklin 在构建时自动加载（构建前会重新 include）。
### 其中定义的 hfun_* 函数可以在 Markdown 页面里用 {{函数名 参数}} 调用。

# ---------------------------------------------------------------------------
# 博客文章清单：新增文章时在这里加一行，同时把 .md 放到 posts/ 下
# ---------------------------------------------------------------------------
const POSTS = [
    (date = "2026-12-25",
     title = "多重分派在会计场景的应用",
     desc = "用折旧方法与报表口径两个维度，看 Julia 如何按类型组合自动选择方法。",
     href = "/posts/multiple-dispatch/"),
    (date = "2026-12-25",
     title = "missing 的三值逻辑：会计数据清洗的语法陷阱",
     desc = "缺失值在比较与聚合中的传播规则，以及 coalesce / skipmissing 的正确用法。",
     href = "/posts/missing-three-valued/"),
]

"""
`{{cards}}` —— 渲染「Julia 笔记」页的文章卡片列表（按日期倒序）。
"""
function hfun_cards()
    items = sort(collect(POSTS); by = p -> p.date, rev = true)
    io = IOBuffer()
    write(io, "<div class=\"cards\">")
    for p in items
        write(io, """
        <a class="card" href="$(p.href)"><div class="card-date">$(p.date)</div><h3 class="card-title">$(p.title)</h3><p class="card-desc">$(p.desc)</p></a>
        """)
    end
    write(io, "</div>")
    return String(take!(io))
end

"""
`{{hero 标题 编号}}` —— 页面顶部的大标题 + 细线 + 页码。

标题里带空格时用引号包起来，例如 `{{hero "Julia 笔记" 06}}`。
"""
function hfun_hero(params)
    ttl = isempty(params) ? "" : params[1]
    num = length(params) > 1 ? params[2] : ""
    return """
    <div class="hero"><h1>$(ttl)</h1><span class="rule"></span><span class="hero-num">$(num)</span></div>
    """
end

"""
`{{posthead}}` —— 文章页头。读取页面里的 `@def post_date`、`@def post_sub` 和 `@def title`。
"""
function hfun_posthead()
    d = something(locvar(:post_date), "")
    s = something(locvar(:post_sub), "")
    t = something(locvar(:title), "")
    return """
    <div class="post-head">
      <a class="post-back" href="/blog/">← Julia 笔记</a>
      <div class="post-date">$(d)</div>
      <div class="post-title">$(t)</div>
      <p class="post-sub">$(s)</p>
    </div>
    """
end

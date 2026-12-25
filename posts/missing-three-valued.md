@def title = "missing 的三值逻辑：会计数据清洗的语法陷阱"
@def hascode = true
@def showall = true

@def post_date = "2026-12-25"
@def post_sub = "缺失值在比较与聚合中的传播规则，以及 coalesce / skipmissing 的正确用法。"

{{posthead}}

明细账里总有空着的格子。Julia 把「没有值」表示成 `missing`，它不是 0，也不是 `null` 对象，而是一个让**整条表达式一起变成 missing** 的标记。会计数据最怕这个：合计栏莫名空白，你以为是公式错了，其实是某一行缺数。

## 缺失值会「传染」

```julia:data
balances = [1200.0, missing, 980.0, 1500.0]

println("sum：", sum(balances))
println("逐项比较：", balances .> 1000)
```

`sum` 返回 `missing` 而不是 3680——这是刻意的：总数确实算不出来，就不该给一个假装正确的数。

## 比较的结果有三种，不是两种

`missing` 参与比较时，结果还是 `missing`，因为它既不能说真也不能说假。

| 表达式 | 结果 | 含义 |
| --- | --- | --- |
| `missing > 1000` | `missing` | 不知道 |
| `missing == missing` | `missing` | 自己等于自己也不知道 |
| `isequal(missing, missing)` | `true` | 要判断「是不是同一个缺失」用 `isequal` |

```julia:truth
println("missing == missing        → ", missing == missing)
println("isequal(missing, missing)  → ", isequal(missing, missing))
println("all([true, missing])       → ", all([true, missing]))
println("any([true, missing])       → ", any([true, missing]))
```

`any` 只要有一个 `true` 就能定案，所以返回 `true`；`all` 因为不知道那一项是真还是假，只能返回 `missing`。写校验规则时要特别小心这一点：`all(x -> x > 0, 数组)` 返回 `missing` 时条件并不成立，但也不会报错，流程会静默走偏。

## 三种正确的处理方式

```julia:handle
# 1) 跳过缺失值参与聚合
println("跳过缺失求和：", sum(skipmissing(balances)))
println("跳过缺失求均值：", sum(skipmissing(balances)) / count(!ismissing, balances))

# 2) 用默认值填充（仅当 0 在业务上说得通）
println("填充为 0：", coalesce.(balances, 0.0))

# 3) 先把缺失行单独挑出来核对
println("缺失行数：", count(ismissing, balances))
```

这三步的顺序建议固定：**先统计缺失、再决定填不填、最后才算指标**。先 `sum` 再补数据，往往会得到一个看起来合理的错误数字。

> `coalesce(x, 0.0)` 只在「0 和缺失含义相同」时才对。应收账款里 0 表示确认无余额，缺失表示还没核对——这两种情况绝不能混为一谈，混了就是对账永远对不平的根源。

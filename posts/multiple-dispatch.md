@def title = "多重分派在会计场景的应用"
@def hascode = true
@def showall = true

@def post_date = "2026-12-25"
@def post_sub = "用折旧方法与报表口径两个例子，看 Julia 如何按类型组合选择方法。"

{{posthead}}

会计里最常见的一类麻烦是：**同一件事，算法不止一种**。折旧可以按直线法、双倍余额递减法算；报送口径又分年度、月度。传统写法要么是一串 `if`，要么给每种组合建一个类。Julia 的做法是多重分派（multiple dispatch）——方法由**所有参数的类型**共同决定。

下面每个代码块都会在构建本站时真实执行。

## 先定义「折旧方法」这个家族

```julia:types
abstract type DepMethod end

struct StraightLine <: DepMethod
    cost::Float64
    residual::Float64
    life::Int
end

struct DoubleDeclining <: DepMethod
    cost::Float64
    residual::Float64
    life::Int
end

println("两种方法都是 DepMethod 的子类型：",
        StraightLine <: DepMethod && DoubleDeclining <: DepMethod)
```

抽象类型 `DepMethod` 只声明「有这么一类东西」，具体参数放在两个结构体里。字段相同，但它们是不同类型——这正是分派能生效的前提。

## 再定义「口径」，然后写组合

```julia:dispatch
abstract type Period end
struct Annual  <: Period end
struct Monthly <: Period end

# 直线法：年折旧额 =（原值 − 净残值）/ 使用年限
depreciation(m::StraightLine, ::Annual)  = (m.cost - m.residual) / m.life
depreciation(m::StraightLine, ::Monthly) = depreciation(m, Annual()) / 12

# 双倍余额递减法：首年年折旧额 = 2 / 使用年限 × 原值
depreciation(m::DoubleDeclining, ::Annual)  = 2 / m.life * m.cost
depreciation(m::DoubleDeclining, ::Monthly) = depreciation(m, Annual()) / 12

println("depreciation 已注册方法数：", length(methods(depreciation)))
```

四个方法，对应「两种方法 × 两种口径」的四格。注意第二、四个方法内部直接调用 `Annual` 版本——**分派在函数内部照样生效**，不需要手写 `if isa(m, ...)`。

## 调用时不用传方法名

```julia:run
a = StraightLine(120_000.0, 6_000.0, 5)      # 原值 12 万，净残值 6 千，5 年
b = DoubleDeclining(120_000.0, 6_000.0, 5)

for (label, m) in ("直线法" => a, "双倍余额递减法" => b)
    y  = depreciation(m, Annual())
    mo = depreciation(m, Monthly())
    println(label, "：年折旧 ", round(y; digits = 2), " 元，月折旧 ", round(mo; digits = 2), " 元")
end
```

调用方只写 `depreciation(m, 口径)`，选哪个方法由 `m` 和口径的真实类型决定。这一点在批量处理时特别省事——把一批资产放进数组，循环里不需要任何分支。

## 加一种口径，不用改任何旧代码

```julia:extend
struct SemiAnnual <: Period end
depreciation(m::StraightLine, ::SemiAnnual) = depreciation(m, Annual()) / 2

println("直线法 半年折旧：", depreciation(a, SemiAnnual()), " 元")
println("depreciation 现有方法数：", length(methods(depreciation)))
```

只新增了一个类型和一行方法，原来四个方法一个字都没动。对会计系统来说这很实用：准则变了、口径多了，改动范围是可预期的，不用去翻旧函数里藏着的 `elseif`。

> 提醒一句：分派不是万能的。当「选择」依赖的是数据内容而不是数据类型（比如按金额区间判断），还是老老实实写条件分支。分派解决的是**类型组合**的爆炸，不是所有逻辑的爆炸。

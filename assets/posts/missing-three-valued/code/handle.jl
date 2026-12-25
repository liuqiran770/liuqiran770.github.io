# This file was generated, do not modify it. # hide
# 1) 跳过缺失值参与聚合
println("跳过缺失求和：", sum(skipmissing(balances)))
println("跳过缺失求均值：", sum(skipmissing(balances)) / count(!ismissing, balances))

# 2) 用默认值填充（仅当 0 在业务上说得通）
println("填充为 0：", coalesce.(balances, 0.0))

# 3) 先把缺失行单独挑出来核对
println("缺失行数：", count(ismissing, balances))
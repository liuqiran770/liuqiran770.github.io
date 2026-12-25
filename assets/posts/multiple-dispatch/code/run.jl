# This file was generated, do not modify it. # hide
a = StraightLine(120_000.0, 6_000.0, 5)      # 原值 12 万，净残值 6 千，5 年
b = DoubleDeclining(120_000.0, 6_000.0, 5)

for (label, m) in ("直线法" => a, "双倍余额递减法" => b)
    y  = depreciation(m, Annual())
    mo = depreciation(m, Monthly())
    println(label, "：年折旧 ", round(y; digits = 2), " 元，月折旧 ", round(mo; digits = 2), " 元")
end
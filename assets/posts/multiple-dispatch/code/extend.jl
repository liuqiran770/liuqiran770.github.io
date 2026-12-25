# This file was generated, do not modify it. # hide
struct SemiAnnual <: Period end
depreciation(m::StraightLine, ::SemiAnnual) = depreciation(m, Annual()) / 2

println("直线法 半年折旧：", depreciation(a, SemiAnnual()), " 元")
println("depreciation 现有方法数：", length(methods(depreciation)))
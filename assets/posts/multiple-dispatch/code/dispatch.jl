# This file was generated, do not modify it. # hide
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
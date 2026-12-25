# This file was generated, do not modify it. # hide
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
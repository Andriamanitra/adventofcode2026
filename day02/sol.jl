colors = Dict(zip("roygbv", 0:5))
program = [get(colors, c, -1) for c in readline()]

step(from, color) = from + mod1(color - from, 6)

part1 = foldl(step, program; init=0)
println("Part 1: $part1")

sort_key(k) = mod1(k, 6)
sorted_program = sort(program; by=sort_key, rev=true)
part2 = foldl(step, sorted_program; init=0)
println("Part 2: $part2")

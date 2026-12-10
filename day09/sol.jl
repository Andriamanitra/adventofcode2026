function solve_part1(grid::Matrix{Char})
    north = grid .∈ "J|L"
    south = grid .∈ "7|F"
    east  = grid .∈ "-FL"
    west  = grid .∈ "-7J"
    not_north = grid .∈ "#7-F"
    not_south = grid .∈ "#J-L"
    not_east = grid .∈ "#J|7"
    not_west = grid .∈ "#L|F"
    not_north[begin, :] .= true
    not_south[end, :] .= true
    not_east[:, end] .= true
    not_west[:, begin] .= true

    known = 0
    while sum(north .+ south .+ east .+ west .== 2) > known
        known = sum(north .+ south .+ east .+ west .== 2)
        not_north[begin+1:end, :] .|= not_south[begin:end-1, :]
        not_south[begin:end-1, :] .|= not_north[begin+1:end, :]
        not_west[:, begin+1:end] .|= not_east[:, begin:end-1]
        not_east[:, begin:end-1] .|= not_west[:, begin+1:end]

        north[begin+1:end, :] .|= south[begin:end-1, :]
        south[begin:end-1, :] .|= north[begin+1:end, :]
        east[:, begin:end-1] .|= west[:, begin+1:end]
        west[:, begin+1:end] .|= east[:, begin:end-1]

        not_north .|= south .+ east .+ west .== 2
        not_south .|= north .+ east .+ west .== 2
        not_east  .|= north .+ south .+ west .== 2
        not_west  .|= north .+ south .+ east .== 2
        north .|= not_south .+ not_east .+ not_west .== 2
        south .|= not_north .+ not_east .+ not_west .== 2
        east  .|= not_north .+ not_south .+ not_west .== 2
        west  .|= not_north .+ not_south .+ not_east .== 2
    end

    #grid[grid .== '#'] .= '#'
    #grid[north .& south] .= '║'
    #grid[north .& east] .= '╚'
    #grid[north .& west] .= '╝'
    #grid[east .& west] .= '═'
    #grid[south .& east] .= '╔'
    #grid[south .& west] .= '╗'
    #grid[grid .== '.'] .= '⋅'
    #println.(join.(eachrow(grid)))

    position_factor = zeros(Int64, size(grid))
    for idx in CartesianIndices(grid)
        position_factor[idx] = 1 + (idx[1] - 1) + 1000 * (idx[2] - 1)
    end

    score = position_factor
    score[north .+ south .+ east .+ west .!= 2] .= 0
    score[north .& south] .*= 2
    score[east .& west] .*= 3
    score[east .& south] .*= 5
    score[west .& south] .*= 7
    score[north .& east] .*= 11
    score[north .& west] .*= 13
    sum(score)
end

grid = stack(collect.(readlines()), dims=1)
part1 = solve_part1(grid)
println("Part 1: $part1")

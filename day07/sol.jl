const Pos = Complex{Float64}

function parse_pos(s)
    x, y = parse.(Pos, split(s, ","))
    x + y*im
end

struct AtInstruction
    thing::String
    pos::Pos
end

struct FromInstruction
    dest::String
    src::String
    delta::Pos
end

struct BetweenInstruction
    a::String
    b::String
    c::String
end

function parse_instruction(s)
    if contains(s, " at ")
        thing, _, _, pos_str = split(s, " ")
        return AtInstruction(thing, parse_pos(pos_str))
    elseif contains(s, " from ")
        dest, _, delta_str, _, src = split(s, " ")
        return FromInstruction(dest, src, parse_pos(delta_str))
    elseif contains(s, " is between ")
        b, _, _, a, _, c = split(s, " ")
        return BetweenInstruction(a, b, c)
    else
        throw("bad instruction '$s'")
    end
end

locations(at::AtInstruction) = [at.thing]
locations(from::FromInstruction) = [from.dest, from.src]
locations(between::BetweenInstruction) = [between.a, between.b, between.c]

function insert_to_mat!(row, v, at::AtInstruction, location2col)
    i = get(location2col, at.thing, nothing)
    row[i] = Pos(1)
    v[begin] = at.pos
end

function insert_to_mat!(row, v, from::FromInstruction, location2col)
    dest = get(location2col, from.dest, nothing)
    src = get(location2col, from.src, nothing)
    row[dest] = Pos(1)
    row[src] = Pos(-1)
    v[begin] = from.delta
end

function insert_to_mat!(row, v, at::BetweenInstruction, location2col)
    a = get(location2col, at.a, nothing)
    b = get(location2col, at.b, nothing)
    c = get(location2col, at.c, nothing)
    row[a] = Pos(1)
    row[b] = Pos(-2)
    row[c] = Pos(1)
end

function get_result(results::Vector{Pos}, location::Int)
    pos = results[location]
    "$(round(Int, pos.re)),$(round(Int, pos.im))"
end

function main()
    instructions = parse_instruction.(readlines())
    location2col = Dict{String, Int}()
    for inst in instructions
        for loc in locations(inst)
            get!(location2col, loc, length(location2col) + 1)
        end
    end

    mat = zeros(Pos, length(instructions), length(location2col))
    v = zeros(Pos, length(instructions))

    for (i, inst) in enumerate(instructions)
        row_view = view(mat, i, :)
        v_view = view(v, i)
        insert_to_mat!(row_view, v_view, inst, location2col)
    end

    # Gaussian elimination
    results = mat \ v

    shovel = get(location2col, "SHOVEL", nothing)
    part1 = get_result(results, shovel)
    println("Part 1: $part1")

    x = get(location2col, "X", nothing)
    part2 = get_result(results, x)
    println("Part 2: $part2")
end

main()

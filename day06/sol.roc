app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

Light : U16

parse_line : Str -> Try((Light, Set(Light)), _)
parse_line = |line| match line {
    "${n}-${rest}" => {
        light = Light.from_str(n)?
        connected_lights =
            rest.split_on(",")
            .map_try(|v| Light.from_str(v))?
        Ok((light, Set.from_list(connected_lights)))
    }
    _ => Err(BadInput)
}

parse_input = |input|
    input
    |> Str.trim()
    |> Str.split_on("\n")
    |> List.map_try(parse_line)
    |> Try.map_ok(Dict.from_list)

parse_adjacency_list : Str -> Try(Dict(Light, Set(Light)), _)
parse_adjacency_list = |input| {
    var $connections = parse_input(input)?
    for (k, vs) in $connections {
        for v in vs {
            $connections = $connections.update(v, |old| match old {
                Ok(old_conns) => Ok(old_conns.insert(k))
                Err(_) => Ok(Set.single(k))
            })
        }
    }
    Ok($connections)
}

peel : Dict(Light, Set(Light)) -> Dict(Light, Set(Light))
peel = |grid| {
    if (grid.len() < 2) return grid

    on_edge = |(_, values)| values.len() < 4
    kept = grid.drop_if(on_edge)
    was_removed = |light| !kept.contains(light)
    peel(kept.map(|_, connected| connected.drop_if(was_removed)))
}

solve_part1 = |input| {
    parse_adjacency_list(input)?
    |> peel
    |> Dict.keys()
    |> List.first()
}

SquareGrid : {
    size: U16,
    distance_from_topleft: Dict(Light, U16),
    distance_from_topright: Dict(Light, U16),
}

distances_from : Light, Dict(Light, Set(Light)) -> Dict(Light, U16)
distances_from = |origin, connections| {
    var $q = [origin]
    var $distances = Dict.single(origin, 0)
    while !$q.is_empty() {
        match $q {
            [curr, .. as rest] => {
                $q = rest
                curr_dist = $distances.get(curr) ?? crash "unreachable"
                for nb in connections.get(curr) ?? Set.empty() {
                    match $distances.get(nb) {
                        Ok(_) => {}
                        Err(KeyNotFound) => {
                            $q = $q.append(nb)
                            $distances = $distances.insert(nb, curr_dist + 1)
                        }
                    }
                }
            }
            [] => break
        }
    }
    $distances
}

min_by = |lst, f|
    lst
    .fold(Try.Err(Empty), |state, curr| {
        val = f(curr)
        match state {
            Err(Empty) => Ok((curr, val))
            Ok((_, prev_val)) if prev_val > val => Ok((curr, val))
            Ok(prev) => Ok(prev)
        }
    })
    .map_ok(|(k, _)| k)

make_grid : Str -> Try(SquareGrid, _)
make_grid = |input| {
    var $connections = parse_adjacency_list(input)?

    (topleft, other_corners) = match $connections.keep_if(|(_, v)| v.len() == 2).keys() {
        [a, b, c, d] => (a, [b, c, d])
        _ => return Err(Need4Corners)
    }

    distance_from_topleft = distances_from(topleft, $connections)

    topright =
        other_corners
        |> min_by(|corner| distance_from_topleft.get(corner) ?? 9001)
        ?? crash "unreachable"

    distance_from_topright = distances_from(topright, $connections)
    size = distance_from_topleft.get(topright) ?? crash "corners are not connected?!"

    Ok({ size, distance_from_topleft, distance_from_topright })
}

find_pos = |grid, light| {
    u = grid.distance_from_topleft.get(light)?
    v = grid.distance_from_topright.get(light)?
    Ok((u, v))
}

uv_to_xy = |{size, ..}, (u, v)| {
    row = (u + v - size + 1) // 2
    col = u - row
    (row, col)
}

test = |actual, expected| {
    if actual != expected {
        dbg {actual, expected}
    }
    actual == expected
}

expect test(uv_to_xy({size: 7}, (0, 6)), (0, 0))
expect test(uv_to_xy({size: 7}, (6, 0)), (0, 6))
expect test(uv_to_xy({size: 7}, (3, 7)), (2, 1))

Part2Params : {
    target: Light,
    known: List({xy: (U16, U16), id: Light})
}
solve_part2 : Str, Part2Params -> Try(Str, _)
solve_part2 = |input, {target, known}| {
    grid = make_grid(input)?

    (target_x, target_y) = uv_to_xy(grid, find_pos(grid, target)?)

    # this is enough information for manual solve in image editor
    dbg {target_x, target_y}
    dbg known.map(|{xy, id}| {
            uv = find_pos(grid, id) ?? crash "known not in grid"
            xy_before = grid |> uv_to_xy(uv)
            {from: xy_before, to: xy}
        })

    known_distances =
        known.map_try(|{xy, id}| {
            known_uv = find_pos(grid, id)?
            (x, y) = uv_to_xy(grid, known_uv)
            d = target_x.abs_diff(x) + target_y.abs_diff(y)
            Ok({ xy, d })
        })?

    min_x = known_distances.map(|{xy: (x, _), d}| x.minus_saturated(d)).min()?
    max_x = known_distances.map(|{xy: (x, _), d}| x + d).max()?
    min_y = known_distances.map(|{xy: (_, y), d}| y.minus_saturated(d)).min()?
    max_y = known_distances.map(|{xy: (_, y), d}| y + d).max()?

    var $answers = []
    for x0 in min_x..=max_x {
        for y0 in min_y..=max_y {
            if known_distances.all(|{xy: (x, y), d}| {
                x.abs_diff(x0) + y.abs_diff(y0) == d
            }) {
                $answers = $answers.append((x0, y0))
            }
        }
    }
    match $answers {
        [] => Err(NotFound)
        [(x, y)] => Ok("${x.to_str()},${y.to_str()}")
        many => Err(ManyAnswers(many))
    }
}

example =
    \\7-8
    \\6-9,8
    \\1-4,6
    \\5-7,6,2
    \\9-2,4
    \\3-1
    \\8-3

example_args = {
    target: 7,
    known: [
        {xy: (11, 20), id: 1},
        {xy: (10, 22), id: 2},
        {xy: (12, 20), id: 3},
    ]
}

expect solve_part1(example)? == 6
expect solve_part2(example, example_args)? == "12,22"

main! = |_args| {
    input =
        Stdin.read_to_end!()?
        |> Str.from_utf8()?

    part1 = solve_part1(input)?.to_str()
    Stdout.line!("Part 1: ${part1}")?

    known = [
        {xy: (47, 30), id: 1},
        {xy: (29, 59), id: 2},
        {xy: (56, 35), id: 3},
    ]

    part2 = solve_part2(input, {target: 2026, known})?
    Stdout.line!("Part 2: ${part2}")?

    Ok({})
}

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

peel : Dict(Light, Set(Light)) -> Dict(Light, Set(Light))
peel = |grid| {
    if (grid.len() < 2) return grid

    on_edge = |(_, values)| values.len() < 4
    kept = grid.drop_if(on_edge)
    was_removed = |light| !kept.contains(light)
    peel(kept.map(|_, connected| connected.drop_if(was_removed)))
}

parse_grid = |input|
    input
    |> Str.trim()
    |> Str.split_on("\n")
    |> List.map_try(parse_line)
    |> Try.map_ok(Dict.from_list)

solve_part1 = |input| {
    var $connections = parse_grid(input)?

    for (k, vs) in $connections {
        for v in vs {
            $connections = $connections.update(v, |old| match old {
                Ok(old_conns) => Ok(old_conns.insert(k))
                Err(Missing) => Ok(Set.single(k))
            })
        }
    }

    peel($connections).keys().first()
}

distance_between : Dict(Light, Set(Light)), Light, Light -> Try(U16, _)
distance_between = |graph, a, b| {
    var $visited = Dict.single(a, 0)
    var $q = [a]
    var $curr = a
    while !$q.is_empty() {
        match $q {
            [first, .. as rest] => {
                $curr = first
                $q = rest
            }
            _ => break
        }
        distance = $visited.get($curr)?
        if $curr == b {
            return Ok(distance)
        }
        for nb in graph.get($curr)? {
            if !$visited.contains(nb) {
                $q = $q.append(nb)
                $visited = $visited.insert(nb, distance+1)
            }
        }
    }
    Err(NoPath)
}

Part2Params : {
    target: Light,
    known: List({x: U16, y: U16, id: Light})
}
solve_part2 : Str, Part2Params -> Try((U16, U16), _)
solve_part2 = |input, {target, known}| {
    var $connections = parse_grid(input)?

    for (k, vs) in $connections {
        for v in vs {
            $connections = $connections.update(v, |old| match old {
                Ok(old_conns) => Ok(old_conns.insert(k))
                Err(Missing) => Ok(Set.single(k))
            })
        }
    }

    known_distances = known.map_try(|{x, y, id}|
        Ok({ x, y, d: distance_between($connections, id, target)? })
    )?

    min_x = known_distances.map(|{x, d, ..}| x - d).min()?
    max_x = known_distances.map(|{x, d, ..}| x + d).max()?
    min_y = known_distances.map(|{y, d, ..}| y - d).min()?
    max_y = known_distances.map(|{y, d, ..}| y + d).max()?

    for x0 in min_x..=max_x {
        for y0 in min_y..=max_y {
            if known_distances.all(|{x, y, d}| {
                x.abs_diff(x0) + y.abs_diff(y0) == d
            })
                return Ok((x0, y0))
        }
    }
    Err(NoAnswer)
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
        {x: 11, y: 20, id: 1},
        {x: 10, y: 22, id: 2},
        {x: 12, y: 20, id: 3},
    ]
}

expect solve_part2(example, example_args)? == (12, 22)

main! = |_args| {
    input =
        Stdin.read_to_end!()?
        |> Str.from_utf8()?

    part1 = solve_part1(input)?.to_str()
    Stdout.line!("Part 1: ${part1}")?

    known = [
        {x: 47, y: 30, id: 1},
        {x: 29, y: 59, id: 2},
        {x: 56, y: 35, id: 3},
    ]
    dbg solve_part2(input, {target: 2026, known})

    Ok({})
}

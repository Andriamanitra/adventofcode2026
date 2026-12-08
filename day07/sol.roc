app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

Location : Str
Coord : Dec
Clue : [
    Position(Coord, Coord),
    From(Location, Coord, Coord),
    Between(Location, Location),
]

parse_clues : Str -> Try(Dict(Location, List(Clue)), _)
parse_clues = |input| {
    parse_line = |line| match line {
        "${thing} is at ${x_},${y_}" => {
            x = Coord.from_str(x_)?
            y = Coord.from_str(y_)?
            Ok((thing, Position(x, y)))
        }
        "${thing} is ${x_},${y_} from ${other}" => {
            x = Coord.from_str(x_)?
            y = Coord.from_str(y_)?
            Ok((thing, From(other, x, y)))
        }
        "${thing} is between ${a} and ${b}" => {
            Ok((thing, Between(a, b)))
        }
        _ => Err(BadLine(line))
    }

    input
    |> Str.split_on("\n")
    |> List.map_try(parse_line)?
    |> List.fold(Dict.empty(), |clues, (k, clue)| add_clue(clues, k, clue))
    |> Ok
}

add_clue : Dict(Location, List(Clue)), Location, Clue -> Dict(Location, List(Clue))
add_clue = |clues, k, clue| {
    clues.update(k, |old| match old {
        Ok([Position(_, _)]) => old
        Ok(v) => Ok(v.append(clue))
        Err(Missing) => Ok([clue])
    })
}

follow = |clues, clue| {
    match clue {
        Position(x, y) => (x, y)
        From(other, dx, dy) => {
            (x, y) = search(clues, other)?
            (x + dx, y + dy)
        }
        Between(a, b) => {
            (x0, y0) = search(clues, a)?
            (x1, y1) = search(clues, b)?
            (x0 + (x1 - x0) // 2, y0 + (y1 - y0) // 2)
        }
    }
    |> Ok
}

search = |clues, needle| {
    clues
    .get(needle)?
    .fold_until(Err(NotFound), |state, clue| {
        match follow(clues, clue) {
            Ok(found) => Break(Ok(found))
            Err(_) => Continue(state)
        }
    })
}

solve_part1 = |input| {
    clues = parse_clues(input)?
    (x, y) = search(clues, "SHOVEL")?
    Ok("${x.to_i32_wrap().to_str()},${y.to_i32_wrap().to_str()}")
}

example =
    \\A is at 10606,13707
    \\B is +17,-161 from A
    \\C is -91,+60 from D
    \\E is at 10379,13888
    \\G is +0,-0 from H
    \\SHOVEL is between F and C
    \\F is at 9960,13817
    \\D is between E and B

expect solve_part1(example)? == "10185,13797"

main! = |_args| {
    input =
        Stdin.read_to_end!()?
        |> Str.from_utf8()?
        |> Str.trim()

    part1 = solve_part1(input)?.to_str()
    Stdout.line!("Part 1: ${part1}")?

    Ok({})
}

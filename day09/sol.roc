app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

Direction : [N, S, E, W]
Trace : [Known(List(Direction)), Damaged]

Grid : List(List(Trace))

byte2trace : U8 -> Trace
byte2trace = |byte| match byte {
    '|' => Known([N, S])
    '-' => Known([W, E])
    'F' => Known([S, E])
    '7' => Known([S, W])
    'L' => Known([N, E])
    'J' => Known([N, W])
    '#' => Known([])
    '.' => Damaged
    _ => crash "bad char in input"
}

parse_grid : Str -> Grid
parse_grid = |input| {
    input
    .split_on("\n")
    .map(|line| line.to_utf8().map(byte2trace))
}

patch : Grid -> Grid
patch = |grid| {
    has_connection = |r, c, d| {
        r_ = r ?? return No
        c_ = c ?? return No
        row = grid.get(r_) ?? return No
        val = row.get(c_) ?? return No
        match val {
            Known(ds) => if (ds.contains(d)) Ya else No
            Damaged => Maybe
        }
    }

    patched = grid.map_with_index(|row, r| {
        row.map_with_index(|this, c| {
            if this != Damaged {
                this
            } else {
                n = has_connection(r.minus_try(1), Ok(c), S)
                s = has_connection(r.plus_try(1), Ok(c), N)
                e = has_connection(Ok(r), c.plus_try(1), W)
                w = has_connection(Ok(r), c.minus_try(1), E)
                match (n, s, e, w) {
                    (Ya, Ya, _, _) => Known([N, S])
                    (_, _, No, No) => Known([N, S])
                    (_, _, Ya, Ya) => Known([W, E])
                    (No, No, _, _) => Known([W, E])
                    (Ya, _, _, Ya) => Known([N, W])
                    (_, No, No, _) => Known([N, W])
                    (Ya, _, Ya, _) => Known([N, E])
                    (_, No, _, No) => Known([N, E])
                    (_, Ya, _, Ya) => Known([S, W])
                    (No, _, No, _) => Known([S, W])
                    (_, Ya, Ya, _) => Known([S, E])
                    (No, _, _, No) => Known([S, E])
                    _ => Damaged
                }
            }
        })
    })

    if patched == grid
        grid
    else
        patch(patched)
}

cost : Trace -> _
cost = |trace| match trace {
    Known([N, S]) => 2
    Known([W, E]) => 3
    Known([S, E]) => 5
    Known([S, W]) => 7
    Known([N, E]) => 11
    Known([N, W]) => 13
    _ => 0
}

calculate_time_to_print = |grid| {
    grid.fold_with_index(0, |acc, row, row_index| {
        row.fold_with_index(acc, |acc_, trace, col_index| {
            multiplier = 1 + row_index + 1000 * col_index
            acc_ + multiplier * cost(trace)
        })
    })
}

solve_part1 = |input|
    parse_grid(input)
    |> patch
    |> calculate_time_to_print

example1 =
    \\F-7
    \\|#|
    \\L-J

example2 =
    \\..........
    \\.|.F..|...
    \\..|....-..
    \\...L.F-..J
    \\L...#...-.
    \\.....-...|
    \\..7#L..|..
    \\|.........
    \\..||..-.-.
    \\..........

expect solve_part1(example1) == 50104
expect solve_part1(example2) == 1853455

main! = |_args| {
    input =
        Stdin.read_to_end!()?
        |> Str.from_utf8()?
        |> Str.trim()

    dbg solve_part1(input)

    Ok({})
}


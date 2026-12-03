app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

iter_grid : Str -> Iter((I32, I32, Str))
iter_grid = |input| {
    grid = input.split_on("\n").map(|row| row.to_utf8())
    grid.fold_with_index([].iter(), |iter, row, r| {
        row.iter().with_index().map(|(c, byte)| {
            val = Str.from_utf8([byte]) ?? ""
            (r.to_i32_wrap(), c.to_i32_wrap(), val)
        })
        |> iter.concat()
    })
}

solve_part1 : Str -> U64
solve_part1 = |input| {
    var $corners = Set.empty()
    var $found = 0.U64
    for (r, c, _) in iter_grid(input).keep_if(|(_, _, v)| v == "#") {
        $found = $found + $corners.to_list().count_if(|(c0, r0)|
            c0 < c and r0 < r and c-c0 == r-r0
            and Set.contains($corners, (c0, r))
            and Set.contains($corners, (c, r0))
        )
        $corners = Set.insert($corners, (c, r))
    }
    $found
}

solve_part2 = |input| {
    var $corners = Set.empty()
    var $found = 0.U64
    for (r, c, _) in iter_grid(input).keep_if(|(_, _, v)| v == "#") {
        $found = $found + $corners.to_list().count_if(|(c0, r0)| {
            dc = c - c0
            dr = r - r0
            r0 <= r and c0 <= c
             and Set.contains($corners, (c0+dr, r0-dc))
             and Set.contains($corners, (c+dr, r-dc))
        })
        $corners = Set.insert($corners, (c, r))
    }
    $found
}

example1 =
    \\#.#.#
    \\.....
    \\#.#.#
    \\.....
    \\#.#.#
expect solve_part1(example1) == 5

example2 =
    \\#####
    \\#####
    \\#####
    \\#####
    \\#####
expect solve_part1(example2) == 30

example3 =
    \\.##..
    \\.##.#
    \\.....
    \\#.##.
    \\..##.
expect solve_part1(example3) == 2

example4 =
    \\#.###
    \\.##.#
    \\##.##
    \\.#.#.
    \\.##.#
expect solve_part2(example4) == 5

example5 =
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
    \\#######
expect solve_part2(example5) == 196

example6 =
    \\#...#
    \\.....
    \\.....
    \\.....
    \\#...#
expect solve_part2(example6) == 1

example7 =
    \\.#...
    \\....#
    \\.....
    \\#....
    \\...#.
expect solve_part2(example7) == 1

example8 =
    \\..#..
    \\.....
    \\#...#
    \\.....
    \\..#..
expect solve_part2(example8) == 1

example9 =
    \\....#..
    \\.......
    \\#......
    \\.......
    \\......#
    \\.......
    \\..#....
expect solve_part2(example9) == 1


main! = |_args| {
    input = Str.from_utf8(Stdin.read_to_end!()?)?

    part1 = solve_part1(input).to_str()
    Stdout.line!("Part 1: ${part1}")?

    part2 = solve_part2(input).to_str()
    Stdout.line!("Part 2: ${part2}")?

    Ok({})
}

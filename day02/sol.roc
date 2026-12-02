app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

Program :: List(I32).{
    parse : Str -> Try(Program, [BadColor])
    parse = |source_code|
        source_code
        .to_utf8()
        .map_try(|color| match color {
            114 => Ok(0)  # 'r'
            111 => Ok(1)  # 'o'
            121 => Ok(2)  # 'y'
            103 => Ok(3)  # 'g'
            98  => Ok(4)  # 'b'
            118 => Ok(5)  # 'v'
            _ => Err(BadColor)
        })
        .map_ok(|instructions| Program.(instructions))

    maximize_distance : Program -> Program
    maximize_distance = |Program.(instructions)| {
        sorted = instructions.sort_by_reversed(|v| mod1(v, 6))
        Program.(sorted)
    }

    execute : Program -> I32
    execute = |Program.(instructions)|
        instructions.fold(0, travel)
}

mod1 = |a, b| match a % b {
    0 => b
    n => n
}

travel : I32, I32 -> I32
travel = |from, to| {
    a = from % 6 - to
    if a >= 0
        from + 6 - a
    else
        from - a
}

expect travel(2, 4) == 4
expect travel(1, 5) == 5
expect travel(4, 2) == 8
expect travel(4, 1) == 7

solve_part1 : Program -> I32
solve_part1 = |program|
    program.execute()

solve_part2 : Program -> I32
solve_part2 = |program|
    program.maximize_distance().execute()

test = |fn, s| Program.parse(s).map_ok(fn)

expect test(solve_part1, "obbvb") == Ok(16)
expect test(solve_part1, "roygbv") == Ok(11)
expect test(solve_part1, "vbgyor") == Ok(30)
expect test(solve_part1, "vvvvvv") == Ok(35)

expect test(solve_part2, "rybryb") == Ok(32)
expect test(solve_part2, "vrvbvg") == Ok(33)
expect test(solve_part2, "groovyyoyo") == Ok(55)
expect test(solve_part2, "roygbvroygbvroygbv") == Ok(103)

main! = |_args| {
    program = Stdin.read_to_end!()?
        |> Str.from_utf8()?
        |> Str.trim_end()
        |> Program.parse()?
    Stdout.line!("Part 1: ${solve_part1(program).to_str()}")?
    Stdout.line!("Part 2: ${solve_part2(program).to_str()}")?
    Ok({})
}

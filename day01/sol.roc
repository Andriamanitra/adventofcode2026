app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

solve = |sort_fn| {
    |ids| {
        add1 : Try(U32, [Missing]) -> Try(U32, [Missing])
        add1 = |value| match value {
            Ok(n) => Ok(n+1)
            Err(Missing) => Ok(1)
        }
        ids
        |> List.fold(Dict.empty(), |dict, k| Dict.update(dict, k, add1))
        |> Dict.to_list
        |> sort_fn(|(_, count)| count)
        |> List.take_first(3)
        |> List.fold(1, |acc, (id, _)| acc * id)
        |> U32.to_str
    }
}

solve_part1 : List(U32) -> Str
solve_part1 = solve(List.sort_by_reversed)

solve_part2 : List(U32) -> Str
solve_part2 = solve(List.sort_by)

expect solve_part1([1,2,3,4,1,2,3]) == "6"
expect solve_part2([1,2,3,4,4]) == "6"

main! = |_arg| {
    lines =
        Stdin.lines()
        |> Stream.collect!
        |> List.map_try(|item| match item {
            Ok(line) => Json.parse(line)
            Err(_) => Err(StdinProblems)
        })?
    Stdout.line!("Part 1: ${solve_part1(lines)}")?
    Stdout.line!("Part 2: ${solve_part2(lines)}")?
    Ok({})
}

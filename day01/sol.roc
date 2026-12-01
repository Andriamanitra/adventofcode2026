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
        counts = List.fold(ids, Dict.empty(), |dict, k| Dict.update(dict, k, add1))

        Dict.to_list(counts)
        |> sort_fn(|(_, count)| count)
        |> List.take_first(3)
        |> List.fold(1, |acc, (id, _)| acc * id)
        |> U32.to_str
    }
}

solvePart1 : List(U32) -> Str
solvePart1 = solve(List.sort_by_reversed)

solvePart2 : List(U32) -> Str
solvePart2 = solve(List.sort_by)

expect solvePart1([1,2,3,4,1,2,3]) == "6"
expect solvePart2([1,2,3,4,4]) == "6"

main! = |_arg| {
    lines =
        Stdin.lines()
        |> Stream.collect!
        |> List.map_try(|item| match item {
            Ok(line) => Json.parse(line)
            Err(_) => Err(StdinProblems)
        })?
    Stdout.line!("Part 1: ${solvePart1(lines)}")?
    Stdout.line!("Part 2: ${solvePart2(lines)}")?
    Ok({})
}

app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

find_shortest_repeating_prefix = |word| {
    bytes = word.to_utf8()
    word_length = bytes.len()

    is_good = |length| {
        for start in 0..<length {
            var $first = '?'
            for curr in (start..<word_length).step_by(length) {
                c = bytes.get(curr) ?? crash "unreachable"
                if c != '?' {
                    if $first == '?' {
                        $first = c
                    } else if $first != c {
                        return False
                    }
                }
            }
        }
        True
    }

    for length in 1..<word_length
        if is_good(length)
            return length

    word_length
}

solve_part1 = |words|
    words
    .map(find_shortest_repeating_prefix)
    .sum()

solve_part2 = |words|
    words
    |> Str.join_with("")
    |> find_shortest_repeating_prefix

main! = |_args| {
    input = Stdin.lines()
    |> Stream.collect!()
    |> List.map_try(|line| line)?

    part1 = solve_part1(input).to_str()
    Stdout.line!("Part 1: ${part1}")?

    part2 = solve_part2(input).to_str()
    Stdout.line!("Part 2: ${part2}")?

    Ok({})
}

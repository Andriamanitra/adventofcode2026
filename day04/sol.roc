app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

Color := [None, Red, Orange, Yellow, Blue, Green, Violet]

shortest_instructions = |word| {
    color_positions = word
        .iter_utf8()
        .with_index()
        .keep_if(|(_, byte)| byte != '?')
        .map(|(index, color)| match color {
            'r' => (index, Red)
            'o' => (index, Orange)
            'y' => (index, Yellow)
            'b' => (index, Blue)
            'g' => (index, Green)
            'v' => (index, Violet)
            _ => crash "bad color!"
        })

    is_good = |length| {
        var $slots = List.repeat(None, length)
        for (index, color) in color_positions {
            i = index % length
            match $slots.get(i) ?? crash "unreachable" {
                None => {
                    $slots = $slots.set(i, color) ?? crash "unreachable"
                }
                v => if v != color {
                    return False
                }
            }
        }
        True
    }

    word_length = word.count_utf8_bytes()
    (1..<word_length).iter().collect()
        |> List.find_first(is_good)
        ?? word_length
}

solve_part1 = |words|
    words
    .map(shortest_instructions)
    .sum()

solve_part2 = |words|
    words
    |> Str.join_with("")
    |> List.single()
    |> solve_part1()

main! = |_args| {
    input = Stdin.lines()
    |> Stream.collect!()
    |> List.map_try(|a| a)?

    part1 = solve_part1(input).to_str()
    Stdout.line!("Part 1: ${part1}")?

    part2 = solve_part2(input).to_str()
    Stdout.line!("Part 2: ${part2}")?

    Ok({})
}

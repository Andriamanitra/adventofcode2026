app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

parse_input = |input| {
    match input.split_on("\n") {
        [
            "Seed: ${seed}",
            "Password start: ${start}",
            "Password length: ${length}",
        ] => Ok({
            seed: seed.to_utf8(),
            start: U64.from_str(start)?,
            length: U64.from_str(length)?
        })
        _ => Err(BadInput)
    }
}

solve_part1 = |input| {
    {seed, length, start} = parse_input(input)?
    required_length = start + length

    mk_password = |s, n| {
        if s.len() >= required_length
            return s
        new_part = s.drop_first(n-1).take_first(n).rev()
        mk_password(s.concat(new_part), n+1)
    }

    seed.reserve(required_length)
    |> mk_password(1)
    |> List.drop_first(start-1)
    |> List.take_first(length)
    |> Str.from_utf8()
}

# find the index of the smallest triangular number
# strictly less than x
find_triangular_number_index = |x| {
    if (x < 1) crash "no"
    Dec.floor(0.5 * Dec.sqrt(8 * x - 1) - 0.5)
}

solve_part2 = |input, {password_start_offset}| {
    {seed, length, start} = parse_input(input)?
    seed_len = seed.len().to_dec()
    len = length.to_dec()
    actual_start = password_start_offset - 1 + start.to_dec()

    index_to_letter = |idx| {
        if idx <= seed_len
            return seed.get_wrap(idx.to_u64_wrap()) ?? crash "unreachable"
        j = find_triangular_number_index(idx - seed_len + 1)
        current_len = j+1
        char_count_before = seed_len + j * (j + 1) // 2
        index_in_current = current_len - (idx - char_count_before) - 1
        index_to_letter(j + index_in_current)
    }

    (actual_start..<actual_start+len)
    .iter()
    .map(|i| index_to_letter(i))
    |> List.from_iter()
    |> Str.from_utf8()
}

test = |actual, expected| {
    if actual != expected {
        dbg {actual, expected}
    }
    actual == expected
}

# 1 23 456 7890 12345 67...
expect test(find_triangular_number_index(1), 0)
expect test(find_triangular_number_index(2), 1)
expect test(find_triangular_number_index(3), 1)
expect test(find_triangular_number_index(4), 2)
expect test(find_triangular_number_index(6), 2)
expect test(find_triangular_number_index(7), 3)
expect test(find_triangular_number_index(10), 3)
expect test(find_triangular_number_index(11), 4)
expect test(find_triangular_number_index(15), 4)
expect test(find_triangular_number_index(16), 5)

example =
    \\Seed: abcde
    \\Password start: 60
    \\Password length: 8

expect test(solve_part1(example)?, "dceacbed")
expect test(solve_part2(example, {password_start_offset: 1e14})?, "edebcaac")

example2 =
    \\Seed: abcde
    \\Password start: 1
    \\Password length: 32

expect test(solve_part1(example2)?, "abcdeacbedccaedebcaecdebcaaccdeb")


main! = |_args| {
    input =
        Stdin.read_to_end!()?
        |> Str.from_utf8()?
        |> Str.trim()

    part1 = solve_part1(input)?.to_str()
    Stdout.line!("Part 1: ${part1}")?

    password_start_offset = 1e14
    part2 = solve_part2(input, {password_start_offset,})?.to_str()
    Stdout.line!("Part 2: ${part2}")?

    Ok({})
}

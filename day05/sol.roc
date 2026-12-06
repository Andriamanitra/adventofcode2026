app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

Button := [
    Append(U32),
    Multiply(U32),
    Divide(U32),
    Replace(U32, U32),
    ToOctal,
    Backspace,
].{
    is_eq : _
    to_hash : _

    from_quote : Str -> Try(Button, [BadQuotedBytes(Str)])
    from_quote = |raw| {
        parse_digit : Str -> Try(U32, [BadQuotedBytes(Str)])
        parse_digit = |s| {
            val = U32.from_str(s) ?? return Err(BadQuotedBytes(raw))
            if 0 <= val and val < 10
                Ok(val)
            else
                Err(BadQuotedBytes(raw))
        }

        match raw {
            "[bksp]" => Ok(Backspace)
            "[oct]" => Ok(ToOctal)
            "[*${n}]" => Ok(Multiply(parse_digit(n)?))
            "[/${n}]" => Ok(Divide(parse_digit(n)?))
            "[${a}->${b}]" => Ok(Replace(parse_digit(a)?, parse_digit(b)?))
            "[${n}]" => Ok(Append(parse_digit(n)?))
            _ => Err(BadQuotedBytes(raw))
        }
    }

    octalify : U32 -> U32
    octalify = |value| {
        conv = |magnitude, remaining| {
            if remaining < 8
                return magnitude * remaining
            d = remaining // 8
            r = remaining % 8
            magnitude * r + conv(magnitude * 10, d)
        }

        conv(1, value)
    }

    replacify : U32, U32, U32 -> U32
    replacify = |val, a, b| {
        if val == a return b
        if val < 10 return val

        upper = replacify(val // 10, a, b)
        lastdigit = val % 10
        if lastdigit == a
            upper * 10 + b
        else
            upper * 10 + lastdigit
    }

    press : Button, U32 -> U32
    press = |self, val| match self {
        Append(digit) => val * 10 + digit
        Multiply(multiplier) => val * multiplier
        Divide(divisor) => val // divisor
        Replace(a, b) => replacify(val, a, b)
        ToOctal => octalify(val)
        Backspace => val // 10
    }
}

parse_buttons : Str -> Try(Set(Button), _)
parse_buttons = |button_str|
    button_str.trim()
    |> Str.split_on(" ")
    |> List.map_try(Button.from_quote)?
    |> Set.from_list()
    |> Ok

solve_part1 : Str -> Try(U32, _)
solve_part1 = |button_string| {
    buttons = parse_buttons(button_string)?

    press_all_buttons = |val|
        buttons.map(|b| b.press(val))

    extend_set = |set|
        set.union(set.join_map(press_all_buttons))

    Set.single(0)
    |> extend_set
    |> extend_set
    |> extend_set
    |> Set.iter()
    |> Iter.sum()
    |> Ok
}

solve_part2 : Str -> Try(U32, _)
solve_part2 = |button_string| {
    buttons = parse_buttons(button_string)?

    press_all_buttons = |val|
        buttons
        .map(|b| b.press(val))
        .keep_if(|v| v <= 9999)

    extend_set = |frontier, seen| {
        new_frontier =
            frontier
            .join_map(press_all_buttons)
            .difference(seen)

        if new_frontier.is_empty()
            seen
        else
            extend_set(new_frontier, seen.union(frontier))
    }

    extend_set(Set.single(0), Set.with_capacity(10000))
    |> Set.iter()
    |> Iter.sum()
    |> Ok
}

eq : a, a -> Bool
    where [a.is_eq : a, a -> Bool]
eq = |actual, expected| {
    if expected != actual {
        dbg {expected, actual}
        return False
    }
    True
}

expect eq("[/3]", Button.Divide(3))
expect eq("[0->9]", Button.Replace(0, 9))
expect eq("[oct]", Button.ToOctal)
expect eq("[*5]", Button.Multiply(5))
expect eq("[3]", Button.Append(3))
expect eq("[bksp]", Button.Backspace)

expect eq(Button.octalify(0), 0)
expect eq(Button.octalify(7), 7)
expect eq(Button.octalify(8), 10)
expect eq(Button.octalify(10), 12)
expect eq(Button.octalify(123), 173)
expect eq(Button.octalify(173), 255)
expect eq(Button.octalify(0o1234567), 1234567)

expect eq(Button.replacify(0, 0, 4), 4)
expect eq(Button.replacify(808, 0, 4), 848)
expect eq(Button.replacify(123123, 2, 4), 143143)
expect eq(Button.replacify(111111, 1, 0), 0)
expect eq(Button.replacify(876543210, 5, 9), 876943210)

expect eq(solve_part1("[9] [*9] [/2] [1->9] [oct] [bksp]")?, 4268)
expect eq(solve_part2("[9] [*9] [/2] [1->9] [oct] [bksp]")?, 35332647)

main! = |_args| {
    input = Stdin.read_to_end!()?
        |> Str.from_utf8()?

    part1 = solve_part1(input)?.to_str()
    Stdout.line!("Part 1: ${part1}")?

    part2 = solve_part2(input)?.to_str()
    Stdout.line!("Part 2: ${part2}")?

    Ok({})
}

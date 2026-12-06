app [main!] {
    cli: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst"
}

import cli.Stdout
import cli.Stdin

Button := [
    Append(I32),
    Multiply(I32),
    Divide(I32),
    Replace(I32, I32),
    ToOctal,
    Backspace,
].{
    is_eq : _
    to_hash : _

    from_quote : Str -> Try(Button, [BadQuotedBytes(Str)])
    from_quote = |raw| {
        err = BadQuotedBytes(raw)
        content = raw.drop_prefix("[").drop_suffix("]")
        if content.count_utf8_bytes() != raw.count_utf8_bytes() - 2 {
            return Err(err)
        }

        parse_digit : Str -> Try(I32, [BadQuotedBytes(Str)])
        parse_digit = |s| {
            val = I32.from_str(s) ?? return Err(err)
            if 0 <= val and val < 10
                Ok(val)
            else
                Err(err)
        }

        parse_num : Str -> Try(I32, [BadQuotedBytes(Str)])
        parse_num = |s|
            I32.from_str(s).map_err(|_| err)

        if content == "bksp" {
            Ok(Backspace)
        } else if content == "oct" {
            Ok(ToOctal)
        } else if content.starts_with("*") {
            num = content.drop_prefix("*") |> parse_num()?
            Ok(Multiply(num))
        } else if content.starts_with("/") {
            num = content.drop_prefix("/") |> parse_num()?
            Ok(Divide(num))
        } else if content.contains("->") {
            {before, after} = content.split_first("->") ?? crash "unreachable"
            a = parse_digit(before)?
            b = parse_digit(after)?
            Ok(Replace(a, b))
        } else {
            digit = parse_digit(content)?
            Ok(Append(digit))
        }
    }

    octalify : I32 -> I32
    octalify = |value| {
        conv = |digit_pos, remaining| {
            if remaining < 8 {
                I32.pow(10, digit_pos) * remaining
            } else {
                d = remaining // 8
                r = remaining % 8
                I32.pow(10, digit_pos) * r + conv(digit_pos + 1, d)
            }
        }

        conv(0, value)
    }

    replacify = |val, a, b| {
        if val == a
            return b
        if val < 10
            return val
        upper = replacify(val // 10, a, b)
        lastdigit = val % 10
        if lastdigit == a
            upper * 10 + b
        else
            upper * 10 + lastdigit
    }

    press : Button, I32 -> I32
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
    button_str
    |> Str.trim()
    |> Str.split_on(" ")
    |> List.map_try(Button.from_quote)?
    |> Set.from_list()
    |> Ok

solve_part1 : Str -> Try(I32, _)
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

solve_part2 : Str -> Try(I32, _)
solve_part2 = |button_string| {
    buttons = parse_buttons(button_string)?

    press_all_buttons = |val|
        buttons.map(|b| b.press(val))

    extend_set = |frontier, seen| {
        new_frontier =
            frontier
            .join_map(press_all_buttons)
            .keep_if(|v| v <= 9999)
            .difference(seen)

        if new_frontier.is_empty()
            seen
        else
            extend_set(new_frontier, seen.union(frontier))
    }

    extend_set(Set.single(0), Set.empty())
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

expect eq("[/3]".Button,   Divide(3))
expect eq("[0->9]".Button, Replace(0, 9))
expect eq("[oct]".Button,  ToOctal)
expect eq("[*5]".Button,   Multiply(5))
expect eq("[3]".Button,    Append(3))
expect eq("[bksp]".Button, Backspace)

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
expect eq(Button.replacify(9876543210, 5, 7), 9876743210)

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

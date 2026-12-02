from collections import Counter


COLORS = "roygbv"


def part1(program: str) -> int:
    dist = 0
    for color in program:
        c = COLORS.index(color)
        d = dist % 6
        if c == d:
            dist += 6
        elif c > d:
            dist += c - d
        else:
            dist += 6 - (d - c)
    return dist


def part2(program: str) -> int:
    tally = Counter(program)
    distance = 0
    gap = len(COLORS)
    priority_order = COLORS[0] + COLORS[:0:-1]
    for color in priority_order:
        if tally[color]:
            distance += gap + (tally[color] - 1) * 6
            gap = len(COLORS)
        gap -= 1
    return distance


assert part1("obbvb") == 16
assert part1("roygbv") == 11
assert part1("vbgyor") == 30
assert part1("vvvvvv") == 35

assert part2("rybryb") == 32
assert part2("vrvbvg") == 33
assert part2("groovyyoyo") == 55
assert part2("roygbvroygbvroygbv") == 103

if __name__ == "__main__":
    program = input().strip()
    print("Part 1:", part1(program))
    print("Part 2:", part2(program))

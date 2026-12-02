from collections import Counter


def part1(program: str) -> int:
    dist = 0
    for color in program:
        c = "roygbv".index(color)
        d = dist % 6
        if c == d:
            dist += 6
        elif c > d:
            dist += c - d
        else:
            dist += 6 - (d - c)
    return dist

def part2(program: str) -> int:
    colors = Counter(program)
    distance = 0
    prev = 0
    gap = 6
    COLORS_BY_PRIORITY = "rvbgyo"
    for color in COLORS_BY_PRIORITY:
        if colors[color]:
            distance += gap + (colors[color] - 1) * 6
            gap = 5
        else:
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

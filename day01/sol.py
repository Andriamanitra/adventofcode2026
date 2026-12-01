import heapq
import math
from collections.abc import Generator

ids = sorted(int(line) for line in open(0).read().splitlines())


def counts(xs: list[int]) -> Generator[tuple[int, int]]:
    prev = None
    count = 0
    for x in xs:
        if x == prev:
            count += 1
        else:
            if prev is not None:
                yield count, prev
            prev = x
            count = 1
    yield count, x


for part, selector in enumerate((heapq.nlargest, heapq.nsmallest), 1):
    answer = math.prod(key for _, key in selector(3, counts(ids)))
    print(f"Part {part}: {answer}")

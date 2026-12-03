#include <stdlib.h>
#include <stdio.h>
#include <stdint.h>
#include <stdbool.h>

typedef int32_t i32;

typedef struct Trees {
    size_t count;
    size_t capacity;
    i32* xs;
    i32* ys;
} Trees;

// find coordinates of trees
Trees readpoints(FILE* stream) {
    Trees trees;
    trees.count = 0;
    trees.capacity = 1024;
    trees.xs = malloc(trees.capacity * sizeof(i32));
    trees.ys = malloc(trees.capacity * sizeof(i32));

    i32 x = 0;
    i32 y = 0;
    char c;
    while ((c = fgetc(stream)) != EOF) {
        switch (c) {
            case '\n':
                y++;
                x = 0;
                break;
            case '#':
                if (trees.count >= trees.capacity) {
                    trees.capacity *= 4;
                    trees.xs = realloc(trees.xs, sizeof(i32) * trees.capacity);
                    trees.ys = realloc(trees.ys, sizeof(i32) * trees.capacity);
                }
                trees.xs[trees.count] = x;
                trees.ys[trees.count] = y;
                trees.count++;
            default:
                x++;
        }
    }
    return trees;
}

bool haspoint(Trees* trees, i32 x, i32 y) {
    // the points are ordered by (y,x) so we can binary search
    i32 lo = 0;
    i32 hi = trees->count - 1;
    while (lo <= hi) {
        size_t mid = lo + (hi - lo) / 2;
        if (trees->ys[mid] < y) {
            lo = mid + 1;
        } else if (trees->ys[mid] == y) {
            if (trees->xs[mid] < x) {
                lo = mid + 1;
            } else if (trees->xs[mid] == x) {
                return true;
            } else {
                hi = mid - 1;
            }
        } else {
            hi = mid - 1;
        }
    }
    return false;
}

i32 part1(Trees* trees) {
    i32 squares = 0;
    for (size_t i = 0; i < trees->count; i++) {
        i32 x = trees->xs[i];
        i32 y = trees->ys[i];
        for (size_t j = 0; j < i; j++) {
            i32 x0 = trees->xs[j];
            i32 y0 = trees->ys[j];
            i32 dx = x - x0;
            i32 dy = y - y0;

            if (dx == dy && haspoint(trees, x, y0) && haspoint(trees, x0, y))
                squares++;
        }
    }
    return squares;
}

i32 part2(Trees* trees) {
    i32 squares = 0;
    for (size_t i = 0; i < trees->count; i++) {
        i32 x = trees->xs[i];
        i32 y = trees->ys[i];
        for (size_t j = 0; j < i; j++) {
            i32 x0 = trees->xs[j];
            i32 y0 = trees->ys[j];
            i32 dx = x - x0;
            i32 dy = y - y0;

            if (x > x0 && haspoint(trees, x0+dy, y0-dx) && haspoint(trees, x+dy, y-dx))
                squares++;
        }
    }
    return squares;
}

int main() {
    Trees trees = readpoints(stdin);

    printf("%lu trees\n", trees.count);

    i32 answer1 = part1(&trees);
    printf("Part 1: %d\n", answer1);

    i32 answer2 = part2(&trees);
    printf("Part 2: %d\n", answer2);
}

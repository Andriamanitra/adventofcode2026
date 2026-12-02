#include <assert.h>
#include <stdio.h>
#include <string.h>

int decode(char color) {
    switch (color) {
        case 'r': return 0;
        case 'o': return 1;
        case 'y': return 2;
        case 'g': return 3;
        case 'b': return 4;
        case 'v': return 5;
    }
    return -1;
}

int calculate_distance(const char* program, int n) {
    int distance = 0;
    int curr = 0;
    int next;
    for (size_t i = 0; i < n; i += 1) {
        next = decode(program[i]);
        if (next == -1) break;
        distance += curr < next ? next - curr : 6 - (curr - next);
        curr = next;
    }
    return distance;
}

void optimize_for_distance(char* program, int n) {
    int counts[256] = {0};
    for (size_t i = 0; i < n; i += 1) {
        counts[program[i]]++;
    }
    char* c = "rvbgyo\0";
    char* p = program;
    while (*c) {
        memset(p, *c, counts[*c]);
        p += counts[*c];
        c += 1;
    }
}

int main() {
    size_t n;
    char* program = NULL;
    getline(&program, &n, stdin);

    int part1 = calculate_distance(program, n);
    printf("Part 1: %d\n", part1);

    optimize_for_distance(program, n);
    int part2 = calculate_distance(program, n);
    printf("Part 2: %d\n", part2);

    return 0;
}

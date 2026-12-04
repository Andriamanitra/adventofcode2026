#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <sys/types.h>

typedef struct String {
    size_t size;
    size_t allocated_size;
    char* content;
} String;

void append(String* s1, String* s2) {
    size_t required_size = s1->size + s2->size + 1;
    if (s1->allocated_size < required_size) {
        s1->content = realloc(s1->content, required_size);
    }
    for (size_t i = 0; i < s2->size; i += 1) {
        s1->content[s1->size++] = s2->content[i];
    }
    s1->content[s1->size] = '\0';
}

String String_new() {
    String result;
    result.size = 0;
    result.allocated_size = 0;
    result.content = NULL;
    return result;
}

void String_trim_end(String* str) {
    while (str->size > 0 && str->content[str->size - 1] <= ' ') {
        str->size -= 1;
        str->content[str->size] = '\0';
    }
}

ssize_t getline_str(String* result) {
    ssize_t ret = getline(&result->content, &result->allocated_size, stdin);
    if (ret == -1) {
        result->size = 0;
        return ret;
    }
    result->size = (size_t)ret;
    return ret;
}

size_t find_shortest_repeating_prefix(String* str) {
    char* word = str->content;
    for (size_t length = 1; length < str->size; length += 1) {
        for (size_t start = 0; start < length; start += 1) {
            char first = word[start];
            for (size_t curr = start + length; curr < str->size; curr += length) {
                if (first == '?') {
                    first = word[curr];
                } else if (first != word[curr] && word[curr] != '?') {
                    goto nope;
                }
            }
        }
        return length;
        nope:;
    }
    return str->size;
}

int main() {
    String allwords = String_new();
    String word = String_new();

    size_t part1 = 0;
    while (getline_str(&word) != -1) {
        String_trim_end(&word);
        part1 += find_shortest_repeating_prefix(&word);
        append(&allwords, &word);
    }
    printf("Part 1: %lu\n", part1);

    size_t part2 = find_shortest_repeating_prefix(&allwords);
    printf("Part 2: %lu\n", part2);
}

words = readlines()

function has_repeating_prefix_of_length(len, word)
    slots = zeros(UInt8, len)
    for (i, ch) in enumerate(word)
        i = mod1(i, len)
        c = UInt8(ch)
        if ch == '?'
            continue
        elseif slots[i] == 0
            slots[i] = c
        elseif c != slots[i]
            return false
        end
    end
    true
end

function find_shortest(word::String)
    for len in 1:length(word)-1
        if has_repeating_prefix_of_length(len, word)
            return len
        end
    end
    length(word)
end

println("Part 1: ", sum(find_shortest.(words)))
println("Part 2: ", find_shortest(join(words)))

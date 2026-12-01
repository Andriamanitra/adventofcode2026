a=$<.map(&:to_i).tally
p %i[max_by min_by].map{a.send(it,3){_2}.map{it[0]}.inject:*}

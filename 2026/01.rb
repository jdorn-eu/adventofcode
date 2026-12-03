# frozen_string_literal: true

# read all IDs and count them in hash
ids = Hash.new(0)
IO.foreach('container_ids.txt') do |line|
  id = line.chomp.to_i
  ids[id] += 1 if id.positive?
end

# sort by value, then take only the IDs
ids = ids.sort_by { |_, v| v }.map { |v| v[0] }

# part one: multiply three most common IDs
puts 'Contraptions, Gizmos, and Apparatuses:'
puts ids[-3..].reduce(1) { |m, v| m * v }

# part two: multiply three least common IDs
puts 'Thingamabobs, Thingamajigs, and Screws:'
puts ids[1..3].reduce(1) { |m, v| m * v }

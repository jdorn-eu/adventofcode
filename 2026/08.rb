# frozen_string_literal: true

def required_iterations(pass_start, pass_length, seed_length)
  x = pass_start + pass_length - seed_length

  if x <= 0
    0
  else
    candidate = (Integer.sqrt(1 + 8 * x) - 1) / 2
    candidate += 1 if candidate * (candidate + 1) < 2 * x
    candidate
  end
end

def parse_input(input)
  ret = []
  input.each_line do |line|
    ret << line.chomp.split(' ').last
  end
  p [ret[0], ret[1].to_i, ret[2].to_i]
end

def password(input)
  seed, start, length = parse_input(input)
  iterations = required_iterations(start, length, seed.length)
  iterations.times do |i|
    seed += seed[i..(2 * i)].reverse
  end
  seed[start - 1..start + length - 2]
end

def fast_pass(input)
  seed, start, length = parse_input(input)
  iterations = required_iterations(start, length, seed.length)
  iterations.times do |i|
    seed += seed[i..(2 * i)].reverse
  end
  p seed.chars.map { |c| seed.index(c) }.join
  seed[start - 1..start + length - 2]
end

example = %(Seed: abcde
Password start: 60
Password length: 8)

input = %(Seed: rhkgtncq
Password start: 1320
Password length: 16)

p fast_pass(example)
# p password(input)

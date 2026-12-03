# frozen_string_literal: true

# A large, misty, foggy forest that might be natural or artificial
# only natural forests have the best petrichor
class Forest
  def initialize(input)
    @forest = []

    enum = (if input[-4..] == '.txt'
              IO.foreach(input)
            else
              input.each_line
            end)
    enum.each do |line|
      @forest << line.chomp.chars.map do |t|
        if t == '#'
          1
        elsif t == '.'
          0
        end
      end.compact
    end

    @forest.delete([])

    # get tree coordinates
    @trees = @forest.map.with_index { |r, ri| r.map.with_index { |t, ti| t == 1 ? [ri, ti] : nil }.compact }.flatten(1)
  end

  # counts squares of trees at any rotation
  def squares2
    tree_count = @trees.length
    if tree_count >= 4
      # 1st tree
      @trees.map.with_index do |t1, t1i|
        if (tree_count - t1i) >= 4
          # 2nd tree
          @trees[t1i + 1..].map.with_index do |t2, t2i|
            if (tree_count - t1i - t2i) >= 4
              dist = distance(t1, t2)
              # tree 2 left
              if t2[1] < t1[1]
                @trees[t1i + t2i + 2..].map.with_index do |t3, t3i|
                  if (tree_count - t1i - t2i - t3i) >= 4 && rota(dist, 3) == distance(t3, t1)

                    # 4th tree
                    @trees[t1i + t2i + t3i + 3..].map do |t4|
                      true if distance(t4, t3) == rota(dist, 2) && distance(t2, t4) == rota(dist, 1)
                    end.compact.count
                  else
                    0
                  end
                end.sum

              # tree 2 right
              else

                # 3rd tree
                @trees[t1i + t2i + 2..].map.with_index do |t3, t3i|
                  if (tree_count - t1i - t2i - t3i) >= 4 && rota(dist, 1) == distance(t3, t1)

                    # 4th tree
                    @trees[t1i + t2i + t3i + 3..].map do |t4|
                      true if distance(t4, t3) == rota(dist, 2) && distance(t2, t4) == rota(dist, 3)
                    end.compact.count
                  else
                    0
                  end
                end.sum
              end
            else
              0
            end
          end.sum
        else
          0
        end
      end.sum
    else
      0
    end
  end

  # counts neatly grid-aligned squares of trees (albeit quite inefficiently)
  def squares1
    @forest.map.with_index do |r1, r1i|
      @forest[r1i + 1..].map.with_index do |r2, r2i|
        s = r1.map.with_index do |t1, i|
          t1 + r2[i] == 2
        end
        s.map.with_index do |s1, s1i|
          s[s1i + 1..].map.with_index do |s2, s2i|
            s1 && s2 && s2i == r2i
          end.count(true)
        end.sum
      end.sum
    end.sum
  end

  private

  def distance(tree1, tree2)
    [(tree2[0] - tree1[0]), (tree2[1] - tree1[1])]
  end

  def rota(dist, times)
    ret = dist
    times.times { ret = [-ret[1], ret[0]] }
    ret
  end

  def debug_print(square)
    sq = @forest.map.with_index do |r, ri|
      r.map.with_index do |c, ci|
        square.include?([ri, ci]) && c == 1 ? '#' : '.'
      end
    end
    sq.each do |s|
      s.each { |z| print z }
      puts
    end
  end
end

def test(forest, count)
  output = forest.squares2
  if output == count
    puts 'test passed 🟢'
  else
    puts "test FAILED 🔴 should be: #{count}, but got: #{output}"
  end
  puts "\n"
end

def run_tests
  ## Tests
  f1 = Forest.new(%(
#...#
.....
.....
.....
#...#
                ))
  test(f1, 1)

  f2 = Forest.new(%(
.#...
....#
.....
#....
...#.
                ))
  test(f2, 1)

  f3 = Forest.new(%(
..#..
.....
#...#
.....
..#..
                ))
  test(f3, 1)

  f4 = Forest.new(%(
....#..
.......
#......
.......
......#
.......
..#....
                ))
  test(f4, 1)

  f5 = Forest.new(%(
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
                ))
  test(f5, 6)

  f6 = Forest.new(%(
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
                ))
  test(f6, 6)

  f7 = Forest.new(%(
#.###
.##.#
##.##
.#.#.
.##.#
                ))
  test(f7, 5)

  f8 = Forest.new(%(
#######
#######
#######
#######
#######
#######
#######
                ))
  test(f8, 196)
end

# f = Forest.new('03_input.txt')
# p f.squares2

run_tests

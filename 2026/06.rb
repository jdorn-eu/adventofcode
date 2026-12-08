# frozen_string_literal: true

# A light that is part of an airfield lighting system
class Light
  attr_reader :id, :neighbors

  def initialize(id)
    @id = id
    @neighbors = []
  end

  def add_neighbor(neighbor)
    @neighbors << neighbor unless @neighbors.include? neighbor
  end
end

# An airfield lighting system
class LightingSystem
  def initialize(instructions)
    @lights = []
    enum = if instructions[-4..] == '.txt'
             IO.foreach(instructions)
           else
             instructions.each_line
           end

    enum.each do |line|
      line = line.chomp.strip
      next if line.empty?

      parse_instruction(line)
    end

    # should be a @size x @size grid
    @lights.sort! { |l1, l2| l1.neighbors.count <=> l2.neighbors.count }
    @size = (@lights.count - @lights.count { |l| l.neighbors.count == 4 } + 4) / 4

    # grid preparation
    @grid = []
    @grid[0] = []
    @grid[0][0] = light(98)
    build_grid
  end

  def build_grid
    add_grid_neighbors(0, 0)
  end

  def add_grid_neighbors(x, y)
    old_neighbors = [@grid[x - 1, y], @grid[x, y + 1], @grid[x + 1, y], @grid[x, y - 1]]
    free_neighbors = @grid[x][y].neighbors - old_neighbors
    free_neighbors.sort { |n1, n2| n1.neighbors.count <=> n2.neighbors.count }

    free_neighbors.each do |neighbor|
    end
  end

  # inefficient stuff
  def center
    corner_distance.filter { |l| l[1].uniq.length == 1 }[0][0]
  end

  def corner_distance
    @lights.map do |source|
      [source.id, corners.map do |dest|
        distance(source, dest)
      end]
    end
  end

  # corners are [98, 1075, 925, 758]
  def corners
    @lights.filter { |l| l.neighbors.count == 2 }
  end

  def light(light_id)
    @lights.find { |l| l.id == light_id }
  end

  def distance(light1, light2)
    dist = 0
    visited_lights = [light1]
    previous_neighbors = [light1]
    current_neighbors = []
    loop do
      return dist if previous_neighbors.include? light2
      return -1 if dist > @size**2

      previous_neighbors.each do |l|
        current_neighbors.push(*l.neighbors.filter { |n| !visited_lights.include? n })
      end

      visited_lights.push(*current_neighbors)
      previous_neighbors = current_neighbors.dup
      current_neighbors = []
      dist += 1
    end
  end

  def parse_instruction(instruction)
    instruction = instruction.split('-')
    source_light_id = instruction[0].to_i
    instruction[1].split(',').each do |dest_light_id|
      source_light = add_light(source_light_id)
      dest_light = add_neighbor(source_light, dest_light_id.to_i)
      add_neighbor(dest_light, source_light_id)
    end
  end

  def add_neighbor(source_light, dest_light_id)
    dest_light = add_light(dest_light_id)
    source_light.add_neighbor(dest_light)
    dest_light
  end

  def add_light(light_id)
    old_light = light(light_id)
    return old_light unless old_light.nil?

    light = Light.new(light_id)
    @lights << light
    light
  end
end

ls = LightingSystem.new(%(
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3                      ))

p ls.center

ls2 = LightingSystem.new('06_input.txt')

# corners are [98, 1075, 925, 758]
corners = [98, 1075, 925, 758]
corners.each { |c| p ls2.distance(ls2.light(98), ls2.light(c)) }

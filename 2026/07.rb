# frozen_string_literal: true

# absolute instruction
class AtInstruction
  attr_reader :x, :y

  def initialize(x, y)
    @x = x
    @y = y
  end
end

# instruction relative to a point
class FromInstruction
  attr_reader :x, :y, :from

  def initialize(x, y, from)
    @x = x
    @y = y
    @from = from
  end
end

# instruction between two points
class BetweenInstruction
  attr_reader :a, :b

  def initialize(a, b)
    @a = a
    @b = b
  end
end

# instruction in double direction of another point
class DoubleInstruction
  attr_reader :point, :in_dir

  def initialize(point, in_dir)
    @point = point
    @in_dir = in_dir
  end
end

# a general instruction
class GeneralInstruction
  attr_reader :for, :instruction

  def initialize(input_line)
    p input_line
    input_line = input_line.split(' is ')
    @for = input_line[0]
    if input_line[1].include? 'between'
      input_line = input_line[1].split('between ')
      input_line = input_line[1].split(' and ')
      @instruction = BetweenInstruction.new(input_line[0], input_line[1])
    elsif input_line[1].include? 'from'
      input_line = input_line[1].split(' from ')
      @instruction = FromInstruction.new(input_line[0].split(',')[0].to_i, input_line[0].split(',')[1].to_i,
                                         input_line[1])
    elsif input_line[1].include? 'double'
      input_line = input_line[1].split('double ')
      input_line = input_line[1].split(',')
      @instruction = DoubleInstruction.new(input_line[1], input_line[0])
    else # at
      input_line = input_line[1].split('at ')
      input_line = input_line[1].split(',')
      @instruction = AtInstruction.new(input_line[0].to_i, input_line[1].to_i)
    end
  end
end

# all the instructions
class Instructions
  attr_reader :instructions

  def initialize(input)
    @instructions = []
    additional_instructions = []
    enum = if input[-4..] == '.txt'
             IO.foreach(input)
           else
             input.each_line
           end

    enum.each do |line|
      line = line.chomp.strip
      next if line.empty?

      @instructions << GeneralInstruction.new(line)
      # part two
      if @instructions.last.instruction.is_a? FromInstruction
        # also add the other direction
        line = line.split(' is ')
        old_for = line[0]
        line = line[1].split(' from ')
        old_from = line[1]
        additional_instructions << GeneralInstruction.new(
          "#{old_from} is #{line[0].gsub(/-/, '&').gsub(/\+/, '-').gsub(/&/, '+')} from #{old_for}"
        )
      elsif @instructions.last.instruction.is_a? BetweenInstruction
        # also add the two double instructions
        line = line.split(' is between ')
        middle = line[0]
        line = line[1].split(' and ')
        a = line[0]
        b = line[1]
        additional_instructions << GeneralInstruction.new("#{a} is double #{middle},#{b}")
        additional_instructions << GeneralInstruction.new("#{b} is double #{middle},#{a}")
      end
    end

    @instructions.push(*additional_instructions)
  end

  def coordinate_help(of)
    @recurs_seen = []
    ret = coordinates(of)
    @recurs_seen = []
    ret
  end

  def coordinates(of)
    if !@recurs_seen.find { |r| r[0] == of }.nil?
      @recurs_seen.find { |r| r[0] == of }[1] += 1
      try = @recurs_seen.find { |r| r[0] == of }[1]
    else
      @recurs_seen << [of, 0]
      try = 0
    end

    instruction = @instructions.filter { |inst| inst.for == of }
    at_instruction = instruction.find { |inst| inst.instruction.is_a? AtInstruction }
    instruction = if !at_instruction.nil?
                    at_instruction
                  elsif !instruction[try].nil?
                    instruction[try]
                  else
                    instruction[0]
                  end
    coords = []

    case instruction.instruction
    when AtInstruction
      coords = [instruction.instruction.x, instruction.instruction.y]

    when FromInstruction
      coords_from = coordinates(instruction.instruction.from)
      coords = [
        coords_from[0] + instruction.instruction.x,
        coords_from[1] + instruction.instruction.y
      ]
      @instructions << GeneralInstruction.new("#{of} is at #{coords[0]},#{coords[1]}")

    when BetweenInstruction
      coords_a = coordinates(instruction.instruction.a)
      coords_b = coordinates(instruction.instruction.b)
      coords = [
        (coords_b[0] + coords_a[0]) / 2,
        (coords_b[1] + coords_a[1]) / 2
      ]
      @instructions << GeneralInstruction.new("#{of} is at #{coords[0]},#{coords[1]}")

    when DoubleInstruction
      coords_point = coordinates(instruction.instruction.point)
      coords_in_dir = coordinates(instruction.instruction.in_dir)
      vector_diff = [(coords_in_dir[0] - coords_point[0]).abs, (coords_in_dir[1] - coords_point[1]).abs]
      coords = [
        coords_point[0] + (vector_diff[0] * 2),
        coords_point[1] + (vector_diff[1] * 2)
      ]
      @instructions << GeneralInstruction.new("#{of} is at #{coords[0]},#{coords[1]}")

    end

    p "#{instruction.for} is at #{coords}"
    coords
  end
end

instr = Instructions.new(%(A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B))

p instr.coordinate_help('SHOVEL')

# instr2 = Instructions.new('07_input.txt')

# p instr2.coordinate_help('X')

COLORS = ["r", "o", "y", "g", "b", "v"].freeze
def instructions = Enumerator.new do |yielder|
  n = 1
  loop do
    COLORS.repeated_permutation(n) do |p|
      yielder << p.join
    end
    n += 1
  end
end

class Barcode
  def initialize(input)
    @code = input.chars
  end

  def min_instructions
    instr = instructions.each
    checked_instr = loop do
      input = instr.next
      break input if check_instructions(input)
    end

    checked_instr.length
  end

  def check_instructions(instr)
    instr *= (@code.length / instr.length + 1)
    @code.map.with_index {|c,ci| c == "?" || c == instr[ci]}.count(false) == 0
  end
end

def total_instructions(barcodes)
  barcodes.map do |b|
    bc = Barcode.new(b)
    bc.min_instructions
  end.sum
end

def test
  inputs = ["rgbrgbrgbr", "?rv", "o??v???y", "??bg?v??", "??b?????", "???"]
  output = 16

  if total_instructions(inputs) == output
    puts "test passed"
  else
    puts "test FAILED!"
  end
end

#test

def calculate_sum_p1
  sum = 0
  IO.foreach('04_input.txt') do |input|
    bc = Barcode.new(input.chomp)
    sum += bc.min_instructions
  end
  sum
end

def calculate_p2
  barcode = ""
  IO.foreach('04_input.txt') do |input|
    barcode += input.chomp
  end
  bc = Barcode.new(barcode)
  bc.min_instructions
end

#p calculate_p2

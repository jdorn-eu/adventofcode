# frozen_string_literal: true

# Microwave
class Microwave
  attr_reader :screen

  def initialize(start)
    @screen = start
  end

  def press_button(btn_no)
    new = case btn_no
          when 0
            @screen * 9
          when 1
            @screen.to_s.gsub(/0/, '3').to_i
          when 2
            @screen / 3
          when 3
            @screen * 5
          when 4
            if @screen.zero?
              5
            else
              "#{@screen}5".to_i
            end
          when 5
            @screen.to_s(8).to_i
          when 6
            @screen.to_s.gsub(/1/, '9').to_i
          when 7
            if @screen.zero?
              9
            else
              "#{@screen}9".to_i
            end
          when 8
            if @screen < 10
              0
            else
              @screen.to_s[..-2].to_i
            end
          end

    @screen = new unless new > 9999
  end
end

def smash_buttons
  numbers = [0]
  old_numbers = numbers.dup
  old_size = numbers.length
  sum = 0

  loop do
    old_numbers.each do |start_value|
      results = []
      [0, 1, 2, 3, 4, 5, 6, 7, 8].each do |new_button|
        mv = Microwave.new(start_value)
        mv.press_button(new_button)
        results << mv.screen
      end

      # save all results that are not 0 and new
      results.each do |result|
        next if result.zero? || numbers.include?(result)

        numbers << result
        sum += result
      end

      old_numbers = numbers.dup
    end

    break if numbers.length == old_size

    old_size = numbers.length
  end

  sum
end

p smash_buttons

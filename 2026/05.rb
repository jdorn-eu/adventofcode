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
  numbers = []
  sum = 0
  sequence_length = 1

  3.times do
    [0, 1, 2, 3, 4, 5, 6, 7, 8].repeated_permutation(sequence_length) do |button_sequence|
      # simulate pressing a sequence of buttons on the microwave
      mv = Microwave.new(0)
      old = 0
      button_sequence.each do |button|
        new = mv.press_button(button)
        # optimization 1:
        # stop simulating if a button press does nothing (then a shorter sequence already got the same result)
        break if new == old

        old = new
      end

      # only save result if it is not 0 and if it is a new result
      next unless mv.screen != 0 && !numbers.include?(mv.screen)

      numbers << mv.screen
      sum += mv.screen
    end

    sequence_length += 1
  end

  sum
end

p smash_buttons

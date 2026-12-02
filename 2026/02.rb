# frozen_string_literal: true

WAYPOINTS = 'roygbv'

# Robot traveling along colorful waypoints
class Robot
  attr_reader :program

  def initialize(program)
    @pos = 0
    @program = program
  end

  def distance_travelled
    @pos = 0
    @program.chars.map { |e| travel_to(e) }.sum
  end

  def optimize_program
    optimal_program = ''
    curr = 0
    @program.length.times do
      travel_dist = 6
      attempt_wp = 'r'
      loop do
        attempt_wp = WAYPOINTS[(travel_dist + curr) % 6]
        break if @program.include? attempt_wp

        travel_dist -= 1
      end
      optimal_program += attempt_wp
      curr = WAYPOINTS.index(attempt_wp)
      @program = @program.sub(/#{attempt_wp}/, '')
    end
    @program = optimal_program
  end

  private

  def current_waypoint
    WAYPOINTS[@pos % 6]
  end

  def travel_to(char)
    distance = (WAYPOINTS.index(char) - (@pos % 6) + 6) % 6
    distance = 6 if distance.zero?
    @pos += distance
    distance
  end
end

p Robot.new('roygbv').distance_travelled # 11
p Robot.new('vbgyor').distance_travelled # 30
p Robot.new('vvvvvv').distance_travelled # 35

r1 = Robot.new('vrvbvg')
r1.optimize_program
p r1.program # rvvvbg
p r1.distance_travelled # 33

r2 = Robot.new('groovyyoyo')
r2.optimize_program
p r2.distance_travelled # 55

r3 = Robot.new('roygbvroygbvroygbv')
r3.optimize_program
p r3.distance_travelled # 103

class Button
  attr_reader :action
  attr_reader :arg

  def initialize(input)
    if input[0] == "*"
      @action = :mul
      @arg = input[1..].to_i
    elsif input[0] == "/"
      @action = :div
      @arg = input[1..].to_i
    elsif input.include? "->"
      lhs, _, rhs = input.partition("->")
      @action = :transform
      @arg = [lhs, rhs]
    elsif input == "oct"
      @action = :oct
      @arg = nil
    elsif input == "bksp"
      @action = :bksp
      @arg = nil
    else
      @action = :append
      @arg = input.to_i
    end
  end

  def ==(other)
    self.class == other && other.action == action && other.arg == arg
  end

  alias_method :eql?, :==

  def hash
    [action, arg].hash
  end

  def to_s
    "[#{@action} #{@arg}]"
  end
end

def parse_buttons(s)
  buttons = []
  until s.empty?
    if s.start_with? "["
      button, _, rest = s.partition("]")
      buttons << Button.new(button[1..])
      s = rest.strip
    else
      raise "what is #{s}"
    end
  end
  buttons
end

def step(value, button, part2 = true)
  next_value = case button.action
  when :append
    value * 10 + button.arg
  when :mul
    value * button.arg
  when :div
    value / button.arg
  when :bksp
    value / 10
  when :oct
    value.to_s(8).to_i(10)
  when :transform
    value.to_s.gsub(button.arg[0], button.arg[1]).to_i
  else
    raise "unhandled action #{button.action}"
  end
  if part2 && next_value > 9999
    value
  else
    next_value
  end
end

def part1(buttons)
  Enumerator::Product.new(buttons, buttons, buttons).map do |command|
    command.inject(0) { step(_1, _2) }
  end.to_set.sum
end

def part2(buttons)
  states = {}
  work = buttons.map { [0, it] }
  until work.empty?
    item = work.shift
    next if states.include? item
    init, button = item
    next_value = step(init, button, true)
    states[item] = next_value
    buttons.each do |button|
      work << [next_value, button]
    end
  end
  states.values.to_set.sum
end

buttons = parse_buttons(STDIN.read.strip)
puts "Part 1: #{part1(buttons)}"
puts "Part 2: #{part2(buttons)}"

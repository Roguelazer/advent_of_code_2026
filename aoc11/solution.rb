UNBOUNDED = 1 << 64

Condition = Struct.new(:op, :value) do
  def doesnt_apply?(acc)
    if op == :>
      acc <= value
    elsif op == :<
      acc >= value
    else
      raise "unhandled op #{op}"
    end
  end

  def ranges
    if op == :<
      [VRange.new(-1 * UNBOUNDED, value - 1), VRange.new(value, UNBOUNDED)]
    elsif op == :>
      [VRange.new(value + 1, UNBOUNDED), VRange.new(-1 * UNBOUNDED, value)]
    else
      raise "wat is #{op}"
    end
  end

  def to_s
    "[if acc #{op} #{value}]"
  end

  alias_method :inspect, :to_s
end

Instruction = Struct.new(:lhs, :op, :rhs, :condition) do
  def apply(acc, skip_cond = false)
    unless skip_cond
      return acc if condition&.doesnt_apply?(acc)
    end
    lhs_val = (lhs == :acc) ? acc : lhs
    rhs_val = (rhs == :acc) ? acc : rhs
    (op == :+) ? lhs_val + rhs_val : lhs_val - rhs_val
  end

  def opp_op
    (op == :+) ? :- : :+
  end

  def to_s
    "<acc = #{lhs} #{op} #{rhs} #{condition}>"
  end
end

# INCLUSIVE range type
VRange = Struct.new(:lower, :upper) do
  def apply_inverted(instruction)
    if instruction.op == :+
      self.class.new(
        lower - instruction.rhs,
        upper - instruction.rhs
      )
    else
      self.class.new(
        instruction.lhs - upper,
        instruction.lhs - lower
      )
    end
  end

  def length
    upper - lower + 1
  end

  def is_empty?
    lower > upper
  end

  def include?(value)
    return false if value < lower
    return false if value > upper
    true
  end

  def to_s
    "(#{(lower == (-1 * UNBOUNDED)) ? "∞" : lower}, #{(upper == UNBOUNDED) ? "∞" : upper})"
  end

  def intersect(other)
    self.class.new(
      [lower, other.lower].max, [upper, other.upper].min
    )
  end

  alias_method :inspect, :to_s
end

def parse_operand(s)
  if s == "acc"
    :acc
  else
    s.to_i
  end
end

def parse_condition(terms)
  return nil if terms.nil? || terms.empty?

  unless terms[0] == "if" && terms[1] == "acc"
    raise "Invalid condition #{terms}"
  end
  op = terms[2].to_sym
  val = terms[3].to_i
  Condition.new(op, val)
end

def parse_instruction(terms)
  lhs = parse_operand(terms[0])
  op = terms[1].to_sym
  rhs = parse_operand(terms[2])
  condition = parse_condition(terms[3..])
  Instruction.new(lhs, op, rhs, condition)
end

def parse_input
  STDIN.each_line.map do |line|
    line = line.strip
    next if line.empty?
    raise "Invalid line #{line}" unless line.start_with?("acc = ")
    terms = line.split(" ")[1..]
    parse_instruction(terms[1..])
  end
end

def compact_ranges(orig_list_of_ranges)
  list_of_ranges = orig_list_of_ranges.sort_by { it.lower }
  return list_of_ranges if list_of_ranges.length <= 1

  ranges = []
  current = list_of_ranges.shift
  until list_of_ranges.empty?
    next_range = list_of_ranges.shift
    if next_range.lower > (current.upper + 1)
      ranges << current
      current = next_range
    else
      current = VRange.new(current.lower, [next_range.upper, current.upper].max)
    end
  end
  ranges << current
  ranges
end

def part1(instructions, start)
  acc = start
  instructions.each do |instruction|
    acc = instruction.apply(acc)
  end
  acc
end

def part2(original_instructions)
  instructions = original_instructions.reverse
  applies_ranges = [VRange.new(2026, 2026)]

  instructions.each do |instruction|
    # apply the inverted instruction to each range (for if we took the condition)
    next_applies_ranges = applies_ranges.map { it.apply_inverted(instruction) }
    unless instruction.condition.nil?
      inclusion, exclusion = instruction.condition.ranges
      with_inclusion = next_applies_ranges.map { it.intersect(inclusion) }.filter { !it.is_empty? }
      with_exclusion = applies_ranges.map { it.intersect(exclusion) }.filter { !it.is_empty? }
      next_applies_ranges = compact_ranges(with_inclusion + with_exclusion)
    end
    applies_ranges = next_applies_ranges
  end

  applies_ranges.map { it.length }.sum
end

instructions = parse_input
puts "Part 1: #{part1(instructions, 2026)}"
puts "Part 2: #{part2(instructions)}"

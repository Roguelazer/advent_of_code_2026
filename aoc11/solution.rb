Condition = Struct.new(:op, :value) do
  def doesnt_apply(acc)
    if op == :>
      acc <= value
    elsif op == :<
      acc >= value
    end
  end
end

Instruction = Struct.new(:lhs, :op, :rhs, :condition) do
  def apply(acc, skip_cond = false)
    unless skip_cond
      return acc if condition&.doesnt_apply(acc)
    end
    lhs_val = (lhs == :acc) ? acc : lhs
    rhs_val = (rhs == :acc) ? acc : rhs
    (op == :+) ? lhs_val + rhs_val : lhs_val - rhs_val
  end

  def opp_op
    (op == :+) ? :- : :+
  end

  def invert
    if lhs == :acc
      Instruction.new(:acc, opp_op, rhs, condition)
    elsif op == :-
      Instruction.new(lhs, op, rhs, condition)
    elsif op == :+
      Instruction.new(:acc, :-, lhs, condition)
    else
      raise "wat"
    end
  end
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

def part1(instructions, start)
  acc = start
  instructions.each do |instruction|
    acc = instruction.apply(acc)
  end
  acc
end

def part2(original_instructions)
  instructions = original_instructions.reverse.map(&:invert)
  final_value = 2026
  results = Set[]
  queue = [[final_value, 0]]
  seen = Set[[final_value, 0]]

  until queue.empty?
    acc, instruction_id = queue.shift
    if instruction_id >= instructions.length
      results << acc
      next
    end
    instruction = instructions[instruction_id]
    unless instruction.condition.nil?
      unless seen.include?([acc, instruction_id + 1])
        queue << [acc, instruction_id + 1]
        seen << [acc, instruction_id + 1]
      end
    end
    next_acc = instruction.apply(acc, true)
    unless seen.include?([next_acc, instruction_id + 1])
      queue << [next_acc, instruction_id + 1]
      seen << [next_acc, instruction_id + 1]
    end
  end

  results.filter { part1(original_instructions, it) == 2026 }.count
end

instructions = parse_input
puts "Part 1: #{part1(instructions, 2026)}"
puts "Part 2: #{part2(instructions)}"

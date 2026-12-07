require "z3"

Point = Struct.new(:x, :y)
Ref = Struct.new(:base, :offset)
Midpoint = Struct.new(:lhs, :rhs)

def read_input
  names = Set.new
  rules = STDIN.each_line.filter_map do |line|
    line = line.strip
    next if line.empty?

    if line =~ /([A-Z]+) is at ([0-9]+),([0-9]+)/
      names << $1
      [$1, Point.new($2.to_i, $3.to_i)]
    elsif line =~ /([A-Z]+) is ([+-][0-9]+),([+-][0-9]+) from ([A-Z]+)/
      names << $1
      names << $4
      [$1, Ref.new($4, Point.new($2.to_i, $3.to_i))]
    elsif line =~ /([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/
      names << $1
      names << $2
      names << $3
      [$1, Midpoint.new($2, $3)]
    end
  end
  [names, rules]
end

def solve(names, rules, target)
  vars = {}
  names.each do |name|
    vars[name] = [Z3.Real("#{name}_x"), Z3.Real("#{name}_y")]
  end

  solver = Z3::Solver.new

  rules.each do |ident, rule|
    x, y = vars[ident]
    case rule
    when Point
      solver.assert(x == rule.x)
      solver.assert(y == rule.y)
    when Ref
      base_x, base_y = vars[rule.base]
      solver.assert(x == base_x + rule.offset.x)
      solver.assert(y == base_y + rule.offset.y)
    when Midpoint
      lhs_x, lhs_y = vars[rule.lhs]
      rhs_x, rhs_y = vars[rule.rhs]
      solver.assert(2 * x == lhs_x + rhs_x)
      solver.assert(2 * y == lhs_y + rhs_y)
    end
  end

  if !solver.satisfiable?
    raise "cannot solve"
  end

  model = solver.model

  x, y = vars[target]
  Point.new(model[x].to_s.to_i, model[y].to_s.to_i)
end

names, rules = read_input
puts "Part 1: #{solve(names, rules, "SHOVEL")}"
if names.include? "X"
  puts "Part 2: #{solve(names, rules, "X")}"
end

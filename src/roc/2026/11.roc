import "../../../inputs/2026/11/test" as test_input : Str
import "../../../inputs/2026/11/puzzle" as puzzle_input : Str

NumRange := (I64, I64).{
	new = |from, to| NumRange.(from, to)
	concat : NumRange, NumRange -> List(NumRange)
	concat = |NumRange.(startl, endl) as rl, NumRange.(startr, endr) as rr| {
		if endl + 1 >= startr {
			[
				NumRange.new(
					startl,
					if endl > endr {
						endl
					} else {
						endr
					},
				),
			]
		} else {
			[rl, rr]
		}
	}
	count = |NumRange.(lo, hi)| {
		hi - lo + 1
	}
}

Operation := [Add(I64), SubtractFrom(I64)].{
	from_str : Str -> Try(Operation, _)
	from_str = |input| {
		match input {
			"acc = ${num} - acc" => SubtractFrom(I64.from_str(num)?)
			"acc = acc + ${num}" => Add(I64.from_str(num)?)
			_ => Err(MalformedOperation(input))?
		}
			|> Ok
	}
}

Condition := [Below(I64), Above(I64), Unconditional].{
	from_str : Str -> Try(Condition, _)
	from_str = |input| {
		match input {
			"acc > ${num}" => Above(I64.from_str(num)?)
			"acc < ${num}" => Below(I64.from_str(num)?)
			_ => Err(MalformedCondition(input))?
		}
			|> Ok
	}
}

Instruction := { operation : Operation, condition : Condition }.{
	from_str : Str -> Try(Instruction, _)
	from_str = |line| {
		Instruction.(
			match line.split_first(" if ") {
				Ok({ before, after }) => { operation: Operation.from_str(before)?, condition: Condition.from_str(after)? }
				Err(_) => { operation: Operation.from_str(line)?, condition: Unconditional }
			},
		)
			|> Ok
	}
}

Program := List(Instruction).{
	from_str : Str -> Try(Program, _)
	from_str = |input| {
		Program.(input.split_on("\n").map_try(Instruction.from_str)?) |> Ok
	}

	locate : Program, I64 -> I64
	locate = |Program.(instructions), value| {
		instructions.fold(
			value,
			|acc, instruction| {
				should_run = match instruction.condition {
					Unconditional => True
					Below(target) => acc < target
					Above(target) => acc > target
				}

				if !should_run {
					return acc
				}

				match instruction.operation {
					Add(num) => acc + num
					SubtractFrom(num) => num - acc
				}
			},
		)
	}

	find_ranges_producing : Program, I64 -> List(NumRange)
	find_ranges_producing = |Program.(instructions), num| {
		var $ranges = [NumRange.new(num, num)]
		for instruction in instructions.rev() {
			var $next = []
			for NumRange.(lo, hi) in $ranges {
				match instruction.condition {
					Unconditional => {}
					Below(t) => if hi >= t {
						$next = $next.append(
							NumRange.new(
								if lo > t {
									lo
								} else {
									t
								},
								hi,
							),
						)
					}
					Above(t) => if lo <= t {
						$next = $next.append(
							NumRange.new(
								lo,
								if hi < t {
									hi
								} else {
									t
								},
							),
						)
					}
				}

				(rlo, rhi) = match instruction.operation {
					Add(k) => (lo - k, hi - k)
					SubtractFrom(k) => (k - hi, k - lo)
				}
				match instruction.condition {
					Unconditional => {
						$next = $next.append(NumRange.new(rlo, rhi))
					}
					Below(t) => if rlo < t {
						$next = $next.append(
							NumRange.new(
								rlo,
								if rhi < t - 1 {
									rhi
								} else {
									t - 1
								},
							),
						)
					}
					Above(t) => if rhi > t {
						$next = $next.append(
							NumRange.new(
								if rlo > t + 1 {
									rlo
								} else {
									t + 1
								},
								rhi,
							),
						)
					}
				}
			}

			$ranges = $next
				.sort_by(|NumRange.(lo, _)| lo)
				.fold(
					[],
					|acc, range| match acc {
						[.. as rest, last] => rest.concat(last.concat(range))
						[] => [range]
					},
				)
		}

		$ranges
	}
}

main! = |_| {
	test_program = Program.from_str(test_input)?
	puzzle_program = Program.from_str(puzzle_input)?
	expect test_program.locate(2026) == 3545
	expect puzzle_program.locate(2026) == 14149136
	expect test_program.find_ranges_producing(2026).map(NumRange.count).sum() == 40
	expect puzzle_program.find_ranges_producing(2026).map(NumRange.count).sum() == 128582293467940
	Ok({})
}

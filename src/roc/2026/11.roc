import "../../../inputs/2026/11/test" as test_input : Str
import "../../../inputs/2026/11/puzzle" as puzzle_input : Str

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
}

main! = |_| {
	test_program = Program.from_str(test_input)?
	puzzle_program = Program.from_str(puzzle_input)?
	expect test_program.locate(2026) == 3545
	expect puzzle_program.locate(2026) == 14149136

	Ok({})
}

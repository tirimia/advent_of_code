import "../../../inputs/2026/04/test" as test_input : Str
import "../../../inputs/2026/04/puzzle" as puzzle_input : Str

question_mark = 63

min_instructions : Str -> U64
min_instructions = |barcode| {
	bytes = barcode.to_utf8()
	length = bytes.len()
	for n in (1.U64).range_exclusive_to(length) {
		is_valid = (0.U64).range_exclusive_to(n).iter()
			|> List.from_iter
			|> List.all(
				|start| {
					chars = bytes
						.drop_first(start)
						.iter()
						.step_by(n)
						|> Set.from_iter
					chars.remove(question_mark).len() <= 1
				},
			)
		if is_valid {
			return n
		}
	}
	length
}

expect min_instructions("rgbrgbrgbr") == 3
expect min_instructions("?rv") == 2
expect min_instructions("o??v???y") == 5
expect min_instructions("??bg?v??") == 4
expect min_instructions("??b?????") == 1
expect min_instructions("???") == 1

expect p1(puzzle_input) == 7968
expect p2(puzzle_input) == 1978

p1 = |input| {
	input |> Str.split_on("\n") |> List.map(min_instructions) |> List.sum
}

p2 = |input| {
	input |> Str.split_on("\n") |> Str.join_with("") |> min_instructions
}

main! = |_| {
	dbg (p1(test_input))
	dbg (p1(puzzle_input))
	dbg (p2(puzzle_input))
	Ok({})
}

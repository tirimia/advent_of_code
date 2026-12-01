import "../../../inputs/2026/01/test" as test_input : Str
import "../../../inputs/2026/01/puzzle" as puzzle_input : Str

main! = |_args| {
	test_counts = to_counts(test_input)
	counts = to_counts(puzzle_input)
	expect part_1(test_counts) == 186276
	expect part_1(counts) == 43206436
	expect part_2(test_counts) == 193050
	expect part_2(counts) == 69086280
	Ok({})
}

to_counts : Str -> Dict(U64, U64)
to_counts = |input| {
	input.split_on("\n").map(
		|raw| {
			U64.from_str(raw).ok_or(0)
		},
	).fold(
		Dict.empty(),
		|acc, item| {
			match acc.get(item) {
				Ok(count) => acc.insert(item, count + 1)
				Err(_) => acc.insert(item, 1)
			}
		},
	)
}

ordered_ids : Dict(U64, U64) -> List(U64)
ordered_ids = |counts| {
	counts
		.to_list()
		.sort_by(|item| item.1)
		.map(|item| item.0)
}

part_1 : Dict(U64, U64) -> U64
part_1 = |counts| {
	ordered_ids(counts).take_last(3).fold(1, U64.times)
}

part_2 : Dict(U64, U64) -> U64
part_2 = |counts| {
	ordered_ids(counts).take_first(3).fold(1, U64.times)
}

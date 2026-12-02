import "../../../inputs/2026/02/test" as test_input : List(U8)
import "../../../inputs/2026/02/test2" as test2_input : List(U8)
import "../../../inputs/2026/02/puzzle" as puzzle_input : List(U8)

Color := [Red, Orange, Yellow, Green, Blue, Violet].{
	is_eq : _
	to_hash : _
	distance_ordered = [Color.Red, Color.Violet, Color.Blue, Color.Green, Color.Yellow, Color.Orange]
}

InvalidColor := { tried : U8 }.{
	to_exit! : InvalidColor => [Exit(I8)]
	to_exit! = |{ tried }| {
		echo!("Invalid color byte: ${tried.to_str()}\n")
		Exit(1)
	}
}

to_color : U8 -> Try(Color, InvalidColor)
to_color = |byte| {
	match byte {
		114 => Ok(Color.Red)
		111 => Ok(Color.Orange)
		121 => Ok(Color.Yellow)
		103 => Ok(Color.Green)
		98 => Ok(Color.Blue)
		118 => Ok(Color.Violet)
		other => Err({ tried: other })
	}
}

pattern = [Color.Red, Color.Orange, Color.Yellow, Color.Green, Color.Blue, Color.Violet]

pattern_length = pattern.len()

pattern_dup = pattern.concat(pattern)

main! = |_| {
	test_program = test_input.map_try(to_color).map_err!(InvalidColor.to_exit!)?
	test2_program = test2_input.map_try(to_color).map_err!(InvalidColor.to_exit!)?
	puzzle_program = puzzle_input.map_try(to_color).map_err!(InvalidColor.to_exit!)?
	expect distance(test_program) == Ok(16)
	expect distance(puzzle_program) == Ok(3798)
	expect furthest_distance(test2_program) == Ok(32)
	expect furthest_distance(puzzle_program) == Ok(6313)
	Ok({})
}

distance : List(Color) -> Try(U64, _)
distance = |program| {
	program.fold_try(
		0,
		|dist, next| {
			current = dist % pattern_length
			splits = pattern_dup.split_at(current + 1)
			travel = splits.others.find_first_index(|c| c == next)? + 1
			Ok(dist + travel)
		},
	)
}

furthest_distance = |program| {
	counts = program.fold(
		Dict.empty(),
		|acc, item| {
			match acc.get(item) {
				Ok(count) => acc.insert(item, count + 1)
				Err(_) => acc.insert(item, 1)
			}
		},
	)

	sorted_program = List.join(Color.distance_ordered.map(|c| List.repeat(c, counts.get(c).ok_or(0))))

	distance(sorted_program)
}

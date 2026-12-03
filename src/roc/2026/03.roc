import "../../../inputs/2026/03/test_p1/2/0" as two_square_input0 : Str
import "../../../inputs/2026/03/test_p1/2/1" as two_square_input1 : Str
import "../../../inputs/2026/03/test_p1/2/2" as two_square_input2 : Str
import "../../../inputs/2026/03/test_p1/5" as five_square_input : Str
import "../../../inputs/2026/03/test_p1/30" as thirty_square_input : Str
import "../../../inputs/2026/03/test_p2/6" as six_rot_square_input : Str
import "../../../inputs/2026/03/test_p2/5" as five_rot_square_input : Str
import "../../../inputs/2026/03/test_p2/196" as hundredninetysix_rot_square_input : Str
import "../../../inputs/2026/03/puzzle" as puzzle_input : Str

solve_p2 = |input| {
	input |> to_puzzle |> count_squares_with_rotation
}

solve_p1 = |input| {
	input |> to_puzzle |> count_squares
}

main! = |_| {
	expect solve_p1(two_square_input0) == 2
	expect solve_p1(two_square_input1) == 2
	expect solve_p1(two_square_input2) == 2
	expect solve_p1(five_square_input) == 5
	expect solve_p1(thirty_square_input) == 30
	expect solve_p1(puzzle_input) == 368
	expect solve_p2(five_rot_square_input) == 5
	expect solve_p2(six_rot_square_input) == 6
	expect solve_p2(hundredninetysix_rot_square_input) == 196
	expect solve_p2(puzzle_input) == 2072
	Ok({})
}

Coord : (U64, U64)

Puzzle : List(Coord)

to_puzzle : Str -> Puzzle
to_puzzle = |input| {
	input
		|>
		Str.split_on("\n")
		|>
		List.map_with_index(
			|row, row_idx| {
				row.iter_utf8().with_index().keep_if(
					|(_col_idx, byte)| {
						byte == 35 # "#"
					},
				).map(
					|(col, _)| {
						(row_idx, col)
					},
				)
					|> List.from_iter
			},
		)
		|>
		List.join
}

count_squares : Puzzle -> U64
count_squares = |puzzle| {
	coords = Set.from_list(puzzle)
	puzzle.fold_with_index(
		0,
		|acc, coord, idx| {
			# For each try to find matches
			remaining = puzzle.drop_first(idx + 1)
			same_row = remaining.keep_if(
				|c| {
					c.0 == coord.0
				},
			)

			possible_squares = same_row.keep_if(
				|same| {
					dx = same.1 - coord.1
					coords.contains((coord.0 + dx, coord.1)) and coords.contains((same.0 + dx, same.1))
				},
			)
			acc + possible_squares.len()
		},
	)
}

count_squares_with_rotation : Puzzle -> U64
count_squares_with_rotation = |puzzle| {
	coords = Set.from_list(puzzle)
	puzzle.fold_with_index(
		0,
		|acc, coord, idx| {
			# For each try to find matches
			remaining = puzzle.drop_first(idx + 1)
			to_right = remaining.keep_if(
				|c| {
					c.1 > coord.1
				},
			)
			possible_squares = to_right.keep_if(
				|right| {
					(dx, dy) = match (right.1.minus_try(coord.1), right.0.minus_try(coord.0)) {
						(Ok(x), Ok(y)) => (x, y)
						_ => return False
					}

					third_x = match coord.1.minus_try(dy) {
						Ok(x) => x
						Err(_) => return False
					}
					third = (coord.0 + dx, third_x)
					fourth = (third.0 + dy, third.1 + dx)
					coords.contains(third) and coords.contains(fourth)
				},
			)
			acc + possible_squares.len()
		},
	)
}

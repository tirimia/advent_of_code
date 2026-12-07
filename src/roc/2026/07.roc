import "../../../inputs/2026/07/test" as test_input : Str
import "../../../inputs/2026/07/puzzle" as puzzle_input : Str

main! = |_| {
	test_directions = to_directions(test_input)?
	puzzle_directions = to_directions(puzzle_input)?
	expect get_location_in(test_directions, "SHOVEL") == Ok((10185, 13797))
	expect get_location_in(puzzle_directions, "SHOVEL") == Ok((15512, 14274))
	Ok({})
}

ID : Str

Location : (I64, I64)

Delta : Location

Coordinates := [At(Location), From(ID, Delta), Between(ID, ID)]

Directions : Dict(ID, Coordinates)

coords_from_raw : Str -> Try(Location, _)
coords_from_raw = |input| {
	{ before: x, after: y } = input.split_first(",")?
	Ok((I64.from_str(x)?, I64.from_str(y)?))
}

UnsupportedFormat := Str

to_directions : Str -> Try(Directions, _)
to_directions = |input| {
	input.split_on("\n").map_try(
		|line| {
			elems = line.split_on(" ")
			match elems {
				[id, "is", "at", coords] => Ok((id, At(coords_from_raw(coords)?)))
				[id, "is", delta, "from", target] => Ok((id, From(target, coords_from_raw(delta)?)))
				[id, "is", "between", first, "and", second] => Ok((id, Between(first, second)))
				_ => Err(UnsupportedFormat("unsupported line format '${line}'"))
			}
		},
	)?
		|> Dict.from_list
		|> Ok
}

get_location_in : Directions, ID -> Try(Location, _)
get_location_in = |directions, id| {
	match directions.get(id)? {
		At(location) => location
		From(other, delta) => {
			(x, y) = get_location_in(directions, other)?
			(x + delta.0, y + delta.1)
		}
		Between(first, second) => {
			(fx, fy) = get_location_in(directions, first)?
			(sx, sy) = get_location_in(directions, second)?
			((fx + sx) // 2, (fy + sy) // 2)
		}
	}
		|> Ok
}

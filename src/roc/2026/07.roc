import "../../../inputs/2026/07/test" as test_input : Str
import "../../../inputs/2026/07/puzzle" as puzzle_input : Str

main! = |_| {
	test_rules = to_rules(test_input)?
	puzzle_rules = to_rules(puzzle_input)?
	expect get_location_in(Dict.from_list(test_rules), "SHOVEL") == Ok((10185, 13797))
	expect get_location_in(Dict.from_list(puzzle_rules), "SHOVEL") == Ok((15512, 14274))

	test_solved = solve_all(test_rules)
	puzzle_solved = solve_all(puzzle_rules)
	expect test_solved.get("SHOVEL") == Ok((10185, 13797))
	expect puzzle_solved.get("SHOVEL") == Ok((15512, 14274))
	expect puzzle_solved.get("X") == Ok((12187, 14041))
	Ok({})
}

ID : Str

Location : (I64, I64)

Delta : Location

Coordinates := [At(Location), From(ID, Delta), Between(ID, ID)]

Rule : (ID, Coordinates)

Directions : Dict(ID, Coordinates)

coords_from_raw : Str -> Try(Location, _)
coords_from_raw = |input| {
	{ before: x, after: y } = input.split_first(",")?
	Ok((I64.from_str(x)?, I64.from_str(y)?))
}

UnsupportedFormat := Str

to_rules : Str -> Try(List(Rule), _)
to_rules = |input| {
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
	)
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

Equation : { coeffs : Dict(ID, F64), rx : F64, ry : F64 }

eps = 0.000000001

add_coeff : Dict(ID, F64), ID, F64 -> Dict(ID, F64)
add_coeff = |coeffs, id, delta| {
	next = (coeffs.get(id) ?? 0.0) + delta
	if next.abs() < eps {
		coeffs.remove(id)
	} else {
		coeffs.insert(id, next)
	}
}

to_equation : Rule -> Equation
to_equation = |(id, coords)| {
	match coords {
		At((x, y)) => { coeffs: add_coeff(Dict.empty(), id, 1.0), rx: x.to_f64(), ry: y.to_f64() }
		From(other, (dx, dy)) => {
			coeffs: Dict.empty()
				|> add_coeff(id, 1.0)
				|> add_coeff(other, -1.0),
			rx: dx.to_f64(),
			ry: dy.to_f64(),
		}
		Between(first, second) => {
			coeffs: Dict.empty()
				|> add_coeff(id, 2.0)
				|> add_coeff(first, -1.0)
				|> add_coeff(second, -1.0),
			rx: 0.0,
			ry: 0.0,
		}
	}
}

substitute : Equation, ID, Equation -> Equation
substitute = |eq, var_id, pivot| {
	match eq.coeffs.get(var_id) {
		Err(_) => eq
		Ok(c) => {
			coeffs = pivot.coeffs.to_list().fold(
				eq.coeffs.remove(var_id),
				|acc, (k, v)| add_coeff(acc, k, -c * v),
			)
			{ coeffs, rx: eq.rx - c * pivot.rx, ry: eq.ry - c * pivot.ry }
		}
	}
}

solve_all : List(Rule) -> Dict(ID, Location)
solve_all = |rules| {
	pivots = rules.fold(
		Dict.empty(),
		|acc, rule| {
			eq = to_equation(rule)
			# Materialize keys separately to avoid Roc's Dict.to_list/remove aliasing bug
			eq_ids = eq.coeffs.to_list().map(|(id, _)| id)
			reduced = eq_ids.fold(
				eq,
				|cur, id| {
					match acc.get(id) {
						Ok(pivot) => substitute(cur, id, pivot)
						Err(_) => cur
					}
				},
			)

			match reduced.coeffs.to_list() {
				[] => acc
				[(pivot_id, pivot_coeff), ..] => {
					normalized = {
						coeffs: reduced.coeffs.remove(pivot_id).to_list().fold(
							Dict.empty(),
							|c_acc, (k, v)| c_acc.insert(k, v / pivot_coeff),
						),
						rx: reduced.rx / pivot_coeff,
						ry: reduced.ry / pivot_coeff,
					}
					acc.to_list()
						.fold(
							Dict.empty(),
							|p_acc, (id, row)| p_acc.insert(id, substitute(row, pivot_id, normalized)),
						)
						.insert(pivot_id, normalized)
				}
			}
		},
	)

	pivots.to_list().fold(
		Dict.empty(),
		|acc, (id, row)| {
			if row.coeffs.is_empty() {
				match (row.rx.round_to_i64_try(), row.ry.round_to_i64_try()) {
					(Ok(x), Ok(y)) => acc.insert(id, (x, y))
					_ => acc
				}
			} else {
				acc
			}
		},
	)
}

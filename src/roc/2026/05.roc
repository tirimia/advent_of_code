Button := [Digit(U64), Divide(U64), Multiply(U64), FromTo(U64, U64), Octal, Backspace]

# [9] [*9] [/2] [1->9] [oct] [bksp]
test : List(Button)
test = [Digit(9), Multiply(9), Divide(2), FromTo(1, 9), Octal, Backspace]

# [0->4] [/2] [oct] [8] [*7] [1->9] [*6] [bksp] [9]
puzzle : List(Button)
puzzle = [FromTo(0, 4), Divide(2), Octal, Digit(8), Multiply(7), FromTo(1, 9), Multiply(6), Backspace, Digit(9)]

sequences_up_to : U64, List(a) -> List(List(a))
sequences_up_to = |max_len, list| {
	match (max_len, list) {
		(0, _) => [[]]
		(_, []) => [[]]
		(_, elems) => {
			sub = sequences_up_to(max_len - 1, elems)
			longer = elems.join_map(|x| sub.map(|y| [x].concat(y)))
			[[]].concat(longer)
		}
	}
}

to_octal : Str -> Str
to_octal = |num| {
	var $n = U128.from_str(num).ok_or(0)
	if $n == 0 {
		return "0"
	}
	var $acc = ""
	while $n > 0 {
		$acc = ($n % 8).to_str().concat($acc)
		$n = $n // 8
	}
	$acc
}

press : Str, Button -> Str
press = |given, button| {
	new_val = match button {
		Backspace => match given.drop_last_bytes(1) {
			Ok("") | Err(_) => "0"
			Ok(rem) => rem
		}
		Octal => to_octal(given)
		FromTo(from, to) => given.replace_each(from.to_str(), to.to_str())
		Multiply(by) => (U64.from_str(given).ok_or(0) * by).to_str()
		Divide(by) => (U64.from_str(given).ok_or(0) // by).to_str()
		Digit(d) => if given == "0" {
			d.to_str()
		} else {
			"${given}${d.to_str()}"
		}
	}
	if new_val.count_utf8_bytes() > 4 {
		given
	} else {
		new_val
	}
}

p1 : List(Button) -> U64
p1 = |input| {
	combos = sequences_up_to(3, input)
	combos.map(|combo| combo.fold("0", press))
		|> Set.from_list
		|> Set.to_list
		|> List.map(|res| U64.from_str(res).ok_or(0))
		|> List.sum
}

p2 : List(Button) -> U64
p2 = |input| {
	var $values = Set.single("0")
	var $frontier = Set.single("0")
	while !$frontier.is_empty() {
		var $next = Set.empty()
		for value in $frontier {
			for instruction in input {
				candidate = press(value, instruction)
				if !$values.contains(candidate) {
					$next = $next.insert(candidate)
				}
			}
		}
		$values = $values.union($next)
		$frontier = $next
	}
	$values
		.to_list()
		.map(|res| U64.from_str(res).ok_or(0))
		.sum()
}

p2_functional : List(Button) -> U64
p2_functional = |input| {
	go = |visited, frontier| {
		if frontier.is_empty() {
			visited
		} else {
			next = frontier
				.to_list()
				.join_map(|value| input.map(|instruction| press(value, instruction)))
				|> Set.from_list
				|> Set.difference(visited)
			go(visited.union(next), next)
		}
	}
	start = Set.single("0")
	go(start, start)
		.to_list()
		.map(|res| U64.from_str(res).ok_or(0))
		.sum()
}

expect p1(test) == 4268
expect p1(puzzle) == 24395
expect p2(test) == 35332647
expect p2(puzzle) == 41656435
expect p2_functional(test) == 35332647
expect p2_functional(puzzle) == 41656435

main! = |_| {
	Ok({})
}

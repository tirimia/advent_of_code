import "../../../inputs/2026/08/test" as test_input : Str
import "../../../inputs/2026/08/puzzle" as puzzle_input : Str

main! = |_| {
	test_generator = Generator.from_str_try(test_input)?
	puzzle_generator = Generator.from_str_try(puzzle_input)?
	dbg test_generator.password()
	expect test_generator.password() == "dceacbed"
	expect puzzle_generator.password() == "gvcnrpvcfwrngvcn"
	expect test_generator.add_to_start(100000000000000).password() == "edebcaac"
	expect puzzle_generator.add_to_start(100000000000000).password() == "gnfwrrncvgnfrpvg"
	Ok({})
}

Generator :: { seed : Str, start : U64, length : U64 }.{
	add_to_start : Generator, U64 -> Generator
	add_to_start = |self, count| {
		{ ..self, start: self.start + count }
	}

	from_str_try : Str -> Try(Generator, _)
	from_str_try = |input| {
		match input.split_on("\n").map(|line| line.split_on(" ")) {
			[["Seed:", seed], ["Password", "start:", start], ["Password", "length:", length]] => { seed, start: U64.from_str(start)?, length: U64.from_str(length)? }
			_ => Err(MalformedInput)?
		}
			|> Ok
	}

	password : Generator -> Str
	password = |self| {
		seed = self.seed.to_utf8()

		find_step : U64, U64, U64 -> (U64, U64)
		find_step = |idx, step, step_start| {
			if idx < step_start + step {
				(step, step_start)
			} else {
				find_step(idx, step + 1, step_start + step)
			}
		}

		byte_at : U64 -> U8
		byte_at = |idx| {
			match seed.get(idx) {
				Ok(byte) => byte
				Err(_) => {
					(step, step_start) = find_step(idx, 1, seed.len())
					byte_at((2 * step - 2) - (idx - step_start))
				}
			}
		}

		start_idx = self.start - 1
		start_idx
			.range_exclusive_to(start_idx + self.length)
			.iter()
			|> List.from_iter
			|> List.map(byte_at)
			|> Str.from_utf8_lossy
	}
}

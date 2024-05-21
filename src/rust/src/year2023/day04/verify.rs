#[cfg(test)]
mod tests {
    extern crate test;
    use test::{
        black_box,
        Bencher,
    };

    use crate::{
        year2023::day04::{
            part_1,
            part_2,
            Scratchcards,
        },
        Parseable,
    };

    const EXAMPLE_INPUT: &str =
        include_str!("../../../../../inputs/2023/04/example");

    const PUZZLE_INPUT: &str =
        include_str!("../../../../../inputs/2023/04/puzzle");

    #[test]
    fn part1() {
        assert_eq!(
            part_1(
                Scratchcards::parse(EXAMPLE_INPUT)
                    .expect("Parsing the example inputs failed")
            ),
            13
        );
        assert_eq!(
            part_1(
                Scratchcards::parse(PUZZLE_INPUT)
                    .expect("Parsing the puzzle inputs failed")
            ),
            25231
        );
    }

    #[bench]
    fn bench_1(b: &mut Bencher) {
        b.iter(|| {
            black_box(part_1(
                Scratchcards::parse(PUZZLE_INPUT)
                    .expect("Parsing the puzzle inputs failed"),
            ))
        });
    }

    #[test]
    fn part2() {
        assert_eq!(
            part_2(
                Scratchcards::parse(EXAMPLE_INPUT)
                    .expect("Parsing the example inputs failed")
            ),
            30
        );
        assert_eq!(
            part_2(
                Scratchcards::parse(PUZZLE_INPUT)
                    .expect("Parsing the puzzle inputs failed")
            ),
            9721255
        );
    }

    #[bench]
    fn bench_2(b: &mut Bencher) {
        b.iter(|| {
            black_box(part_2(
                Scratchcards::parse(PUZZLE_INPUT)
                    .expect("Parsing the puzzle inputs failed"),
            ))
        });
    }
}

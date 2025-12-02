#[cfg(test)]
mod tests {
    use crate::{
        year2023::day02::{
            ElfGame,
            Solution,
        },
        Parseable,
    };
    extern crate test;
    use test::{
        black_box,
        Bencher,
    };

    const EXAMPLE_INPUTS: &str =
        include_str!("../../../../../inputs/2023/02/example");
    // const SECOND_EXAMPLE_INPUTS: &str =
    //     include_str!("../../../../../inputs/2023/02/example2");
    const PUZZLE_INPUTS: &str =
        include_str!("../../../../../inputs/2023/02/puzzle");

    #[test]
    fn part1() {
        assert_eq!(
            ElfGame::parse(EXAMPLE_INPUTS)
                .expect("Example inputs failed to parse")
                .part_1(),
            8
        );
        assert_eq!(
            ElfGame::parse(PUZZLE_INPUTS)
                .expect("Puzzle inputs could not be parsed")
                .part_1(),
            2105
        );
    }

    #[bench]
    fn bench_1(b: &mut Bencher) {
        b.iter(|| {
            black_box(
                ElfGame::parse(PUZZLE_INPUTS)
                    .expect("Puzzle inputs could not be parsed")
                    .part_1(),
            )
        });
    }

    #[test]
    fn part2_example() {
        assert_eq!(
            ElfGame::parse(EXAMPLE_INPUTS)
                .expect("Example inputs failed to parse")
                .part_2(),
            2286
        );
    }

    #[test]
    fn part2() {
        assert_eq!(
            ElfGame::parse(PUZZLE_INPUTS)
                .expect("Puzzle inputs could not be parsed")
                .part_2(),
            72422
        );
    }

    #[bench]
    fn bench_2(b: &mut Bencher) {
        b.iter(|| {
            black_box(
                ElfGame::parse(PUZZLE_INPUTS)
                    .expect("Puzzle inputs could not be parsed")
                    .part_2(),
            )
        });
    }
    #[bench]
    fn bench_2_parse_outside(b: &mut Bencher) {
        let game = ElfGame::parse(PUZZLE_INPUTS)
            .expect("Puzzle inputs could not be parsed");
        b.iter(|| black_box(game.part_2()));
    }
    // test year2023::day02::verify::tests::bench_2                   ... bench:      27,807 ns/iter (+/- 1,098)
    // test year2023::day02::verify::tests::bench_2_parse_outside     ... bench:      27,726 ns/iter (+/- 626)
}

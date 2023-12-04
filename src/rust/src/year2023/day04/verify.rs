#[cfg(test)]
mod tests {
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
    fn part1_example() {
        assert_eq!(
            part_1(
                Scratchcards::parse(EXAMPLE_INPUT)
                    .expect("Parsing the example inputs failed")
            ),
            13
        );
    }

    #[test]
    fn part1() {
        assert_eq!(
            part_1(
                Scratchcards::parse(PUZZLE_INPUT)
                    .expect("Parsing the puzzle inputs failed")
            ),
            25231
        );
    }

    #[test]
    fn part2_example() {
        assert_eq!(
            part_2(
                Scratchcards::parse(EXAMPLE_INPUT)
                    .expect("Parsing the example inputs failed")
            ),
            30
        );
    }

    #[test]
    fn part2() {
        // 324 too low
        // 8832953 too low
        assert_eq!(
            part_2(
                Scratchcards::parse(PUZZLE_INPUT)
                    .expect("Parsing the puzzle inputs failed")
            ),
            9721255
        );
    }
}

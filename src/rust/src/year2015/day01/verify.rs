#[cfg(test)]
mod tests {
    use crate::year2015::day01::{
        part_1,
        part_2,
        Floor,
        Position,
    };

    const PUZZLE_INPUT: &str =
        include_str!("../../../../../inputs/2015/01/puzzle");

    #[test]
    fn part1_examples() {
        let cases = vec![
            "(())", "()()", "(((", "(()(()(", "))(((((", "())", "))(", ")))",
            ")())())",
        ];
        let expected = vec![0, 0, 3, 3, 3, -1, -1, -3, -3];
        assert_eq!(
            cases
                .into_iter()
                .map(part_1)
                .collect::<Vec<Floor>>(),
            expected
        );
    }

    #[test]
    fn part1() { assert_eq!(part_1(PUZZLE_INPUT), 232) }

    #[test]
    fn part2_examples() {
        let cases = vec![")", "()())"];
        let expected = vec![Some(1), Some(5)];
        assert_eq!(
            cases
                .into_iter()
                .map(part_2)
                .collect::<Vec<Option<Position>>>(),
            expected
        );
    }

    #[test]
    fn part2() { assert_eq!(part_2(PUZZLE_INPUT), Some(1783)) }
}

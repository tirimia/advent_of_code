type SafeReportCount = usize;
type Level = usize;
type Report = Vec<Level>;
type Reports = Vec<Report>;

trait Safe {
    fn is_monotonic(&self) -> bool;
    fn has_appropriate_deltas(&self) -> bool;
    fn is_safe(&self) -> bool {
        self.is_monotonic() && self.has_appropriate_deltas()
    }
    fn is_loosely_safe(&self) -> bool;
}

#[derive(PartialEq, Eq)]
enum Monotonicity {
    Unknown,
    Positive,
    Negative,
}

impl Safe for [usize] {
    fn is_monotonic(&self) -> bool {
        self.iter()
            .map_windows(|[lhs, rhs]| rhs > lhs)
            .try_fold(Monotonicity::Unknown, |acc, increasing| {
                let candidate = if increasing {
                    Monotonicity::Positive
                } else {
                    Monotonicity::Negative
                };
                if acc == Monotonicity::Unknown {
                    Some(candidate)
                } else if candidate == acc {
                    Some(acc)
                } else {
                    None
                }
            })
            .is_some()
    }
    fn has_appropriate_deltas(&self) -> bool {
        self.iter()
            .map_windows(|[lhs, rhs]| (**lhs).abs_diff(**rhs))
            .all(|diff| (1..=3).contains(&diff))
    }

    fn is_loosely_safe(&self) -> bool {
        self.is_safe()
            || (0..self.len()).any(|idx| {
                self[0..idx]
                    .iter()
                    .chain(self[idx + 1..self.len()].iter())
                    .cloned()
                    .collect::<Vec<usize>>()
                    .is_safe()
            })
    }
}

trait Parse {
    fn parse(s: &str) -> Self;
}
impl Parse for Reports {
    fn parse(s: &str) -> Self {
        s.split('\n')
            .map(|report_line| {
                report_line
                    .split(' ')
                    .map(|level| level.parse::<usize>().unwrap())
                    .collect()
            })
            .collect()
    }
}

trait Solution {
    fn part_1(self) -> SafeReportCount;
    fn part_2(self) -> SafeReportCount;
}
impl Solution for Reports {
    fn part_1(self) -> SafeReportCount {
        self.into_iter().filter(|r| r.is_safe()).count()
    }
    fn part_2(self) -> SafeReportCount {
        self.into_iter()
            .filter(|r| r.is_loosely_safe())
            .count()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const EXAMPLE: &str = include_str!("../../../../inputs/2024/02/test");
    const PUZZLE: &str = include_str!("../../../../inputs/2024/02/puzzle");

    #[test]
    fn test_part_1() {
        assert_eq!(Reports::parse(EXAMPLE).part_1(), 2);
        assert_eq!(Reports::parse(PUZZLE).part_1(), 432);
    }

    #[test]
    fn test_part_2() {
        assert_eq!(Reports::parse(EXAMPLE).part_2(), 4);
        assert_eq!(Reports::parse(PUZZLE).part_2(), 488);
    }
}

use std::collections::HashMap;

pub trait Nice {
    fn three_vowels(&self) -> bool;
    fn duplicate_letter(&self) -> bool;
    fn banned_combos(&self) -> bool;
    fn is_nice(&self) -> bool {
        self.three_vowels() && self.duplicate_letter() && !self.banned_combos()
    }
}

pub trait ImprovedNice {
    fn pair_of_non_overlapping_pair(&self) -> bool;
    fn repeated_letter_with_separator(&self) -> bool;
    fn is_nice(&self) -> bool {
        self.pair_of_non_overlapping_pair()
            && self.repeated_letter_with_separator()
    }
}

impl<T: AsRef<str>> ImprovedNice for T {
    fn pair_of_non_overlapping_pair(&self) -> bool {
        let mut pairs: HashMap<(&char, &char), usize> = HashMap::new();
        // Could be Chars::array_chunks , but it's experimental
        for (index, pair) in self
            .as_ref()
            .chars()
            .collect::<Vec<_>>()
            .windows(2)
            .enumerate()
            .filter_map(|(idx, window)| {
                Some((idx, (window.first()?, window.get(1)?)))
            })
        {
            if let Some(idx) = pairs.get(&pair) {
                if idx.lt(&(index - 1)) {
                    return true;
                }
            } else {
                pairs.insert(pair, index);
            }
        }
        false
    }

    fn repeated_letter_with_separator(&self) -> bool {
        self.as_ref()
            .chars()
            .collect::<Vec<_>>()
            .windows(3)
            .any(|window| window.first() == window.get(2))
    }
}

const VOWELS: [char; 5] = ['a', 'e', 'i', 'o', 'u'];

impl<T: AsRef<str>> Nice for T {
    fn three_vowels(&self) -> bool {
        self.as_ref()
            .chars()
            .filter(|c| VOWELS.iter().any(|vowel| vowel == c))
            .count()
            >= 3
    }

    fn duplicate_letter(&self) -> bool {
        self.as_ref()
            .chars()
            .collect::<Vec<_>>()
            .windows(2)
            .any(|window| {
                match window {
                    [lhs, rhs] => lhs == rhs,
                    _ => false,
                }
            })
    }

    fn banned_combos(&self) -> bool {
        self.as_ref()
            .chars()
            .collect::<Vec<_>>()
            .windows(2)
            .any(|window| {
                matches!(
                    window,
                    ['a', 'b'] | ['c', 'd'] | ['p', 'q'] | ['x', 'y']
                )
            })
    }
}

pub fn part_1<T: AsRef<str> + Nice, Items: Iterator<Item = T>>(
    items: Items,
) -> usize {
    items.filter(Nice::is_nice).count()
}

pub fn part_2<T: AsRef<str> + ImprovedNice, Items: Iterator<Item = T>>(
    items: Items,
) -> usize {
    items.filter(ImprovedNice::is_nice).count()
}

#[cfg(test)]
mod tests {
    use super::*;

    const PUZZLE_INPUT: &str =
        include_str!("../../../../inputs/2015/05/puzzle");

    #[test]
    fn test_part_1() {
        assert_eq!(part_1(PUZZLE_INPUT.lines()), 238);
    }

    #[test]
    fn test_part_2() {
        assert!(ImprovedNice::pair_of_non_overlapping_pair(&"xxyxx"));
        assert!(ImprovedNice::repeated_letter_with_separator(&"xxyxx"));
        assert!(!ImprovedNice::pair_of_non_overlapping_pair(&"aaa"));
        assert!(ImprovedNice::is_nice(&"aaaa"));
        assert_eq!(
            [
                "qjhvhtzxzqqjkmpb",
                "xxyxx",
                "uurcxstgmygtbstg",
                "ieodomkazucvgmuy"
            ]
            .iter()
            .map(ImprovedNice::is_nice)
            .collect::<Vec<bool>>(),
            vec![true, true, false, false]
        );
        assert_eq!(part_2(PUZZLE_INPUT.lines()), 69);
    }
}

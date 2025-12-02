// For example:
//
// "" is 2 characters of code (the two double quotes), but the string contains zero characters.
// "abc" is 5 characters of code, but 3 characters in the string data.
// "aaa\"aaa" is 10 characters of code, but the string itself contains six "a" characters and a single, escaped quote character, for a total of 7 characters in the string data.
// "\x27" is 6 characters of code, but the string itself contains just one - an apostrophe ('), escaped using hexadecimal notation.
// Santa's list is a file that contains many double-quoted string literals, one on each line. The only escape sequences used are \\ (which represents a single backslash), \" (which represents a lone double-quote character), and \x plus two hexadecimal characters (which represents a single character with that ASCII code).
//
// Disregarding the whitespace in the file, what is the number of characters of code for string literals minus the number of characters in memory for the values of the strings in total for the entire file?
//
// For example, given the four strings above, the total number of characters of string code (2 + 5 + 10 + 6 = 23) minus the total number of characters in memory for string values (0 + 3 + 7 + 1 = 11) is 23 - 11 = 12.
#[cfg(test)]
mod tests {

    const TEST_INPUT: &str = r#"""
"abc"
"aaa\"aaa"
"\x27""#;
    const PUZZLE_INPUT: &str =
        include_str!("../../../../inputs/2015/08/puzzle");

    trait NewEncoder {
        fn new_encoding(&self) -> String;
    }

    // "" encodes to "\"\"", an increase from 2 characters to 6.
    // "abc" encodes to "\"abc\"", an increase from 5 characters to 9.
    // "aaa\"aaa" encodes to "\"aaa\\\"aaa\"", an increase from 10 characters to 16.
    // "\x27" encodes to "\"\\x27\"", an increase from 6 characters to 11.
    impl NewEncoder for &str {
        fn new_encoding(&self) -> String {
            self.chars()
                .map(|c| {
                    match c {
                        '"' => r#"\""#.to_string(),
                        '\\' => r#"\\"#.to_string(),
                        other => other.to_string(),
                    }
                })
                .collect()
        }
    }

    #[derive(Debug)]
    struct Scanner {
        remaining: String,
        code: usize,
        characters: usize,
    }

    impl Scanner {
        pub fn new(s: &str) -> Self {
            Self {
                remaining: s.chars().rev().collect(),
                code: 0,
                characters: 0,
            }
        }
        fn score(&self) -> usize { self.code - self.characters }
    }

    impl Iterator for Scanner {
        type Item = usize;

        fn next(&mut self) -> Option<Self::Item> {
            let car = self.remaining.pop()?;
            match car {
                '\\' => {
                    match self.remaining.pop()? {
                        'x' => {
                            self.remaining.pop()?;
                            self.remaining.pop()?;
                            self.code += 4;
                        }
                        '\\' | '"' => {
                            self.code += 2;
                        }
                        other => {
                            unreachable!("Unknown escaped character '{other}'")
                        }
                    }
                    self.characters += 1;
                }
                '"' => {
                    self.code += 1;
                }
                _ => {
                    self.code += 1;
                    self.characters += 1;
                }
            };
            Some(self.score())
        }
    }

    fn part_1(input: &str) -> usize {
        input
            .lines()
            .map(Scanner::new)
            .filter_map(Scanner::last)
            .sum()
    }

    fn part_2(input: &str) -> usize {
        input
            .lines()
            .map(|line| line.new_encoding().len() + 2 - line.len())
            .sum()
    }

    #[test]
    fn test_part_1_sample() {
        assert_eq!(part_1(TEST_INPUT), 12);
    }

    #[test]
    fn test_part_1() {
        assert_eq!(part_1(PUZZLE_INPUT), 1342);
    }

    #[test]
    fn test_part_2_sample() {
        assert_eq!(part_2(TEST_INPUT), 19);
    }

    #[test]
    fn test_part_2() {
        assert_eq!(part_2(PUZZLE_INPUT), 2074);
    }
}

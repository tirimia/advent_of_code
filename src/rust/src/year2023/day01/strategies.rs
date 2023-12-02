use super::NUMBERS;
use crate::year2023::day01::CalibrationParser;

pub struct DigitOnlyStrategy;
pub struct DigitAndWordStrategy;

impl DigitAndWordStrategy {
    pub fn recursive_convert(mut current: String, rest: &str) -> String {
        if rest.is_empty() {
            return current;
        }
        if let Some((_, number)) = NUMBERS
            .into_iter()
            .find(|(representation, _)| rest.starts_with(representation))
        {
            current.push(char::from_digit(number, 10).unwrap());
            // Not skipping over whole match because digits can overlap
            // This is relevant when we have to read backwards
            // Ideally we would also scan backwards
        } else {
            current.push(
                rest.chars()
                    .next()
                    .expect("We know that rest has at least 1 character left"),
            )
        }
        Self::recursive_convert(current, &rest[1..])
    }
}

impl CalibrationParser for DigitAndWordStrategy {
    fn parse_calibration(s: &str) -> Option<(usize, usize)> {
        DigitOnlyStrategy::parse_calibration(&Self::recursive_convert(
            String::new(),
            s,
        ))
    }
}

impl CalibrationParser for DigitOnlyStrategy {
    fn parse_calibration(s: &str) -> Option<(usize, usize)> {
        const RADIX: u32 = 10;
        Some((
            s.chars()
                .find(|c| c.is_numeric())?
                .to_digit(RADIX)? as usize,
            s.chars()
                .rev()
                .find(|c| c.is_numeric())?
                .to_digit(RADIX)? as usize,
        ))
    }
}

mod strategies;
mod traits;
mod verify;
use std::marker::PhantomData;
use traits::{
    CalibrationParser,
    Solution,
};

use crate::Parseable;

pub const NUMBERS: [(&str, char); 9] = [
    ("one", '1'),
    ("two", '2'),
    ("three", '3'),
    ("four", '4'),
    ("five", '5'),
    ("six", '6'),
    ("seven", '7'),
    ("eight", '8'),
    ("nine", '9'),
];

type Digits = (usize, usize);
struct Calibration<ParsingStrategy: CalibrationParser> {
    _strategy: PhantomData<ParsingStrategy>,
    digits: Digits,
}

impl<Strategy: CalibrationParser> Parseable for Calibration<Strategy> {
    fn parse(s: &str) -> Option<Self> {
        let digits = Strategy::parse_calibration(s)?;
        Some(Self {
            digits,
            _strategy: PhantomData,
        })
    }
}

impl<T: CalibrationParser> Calibration<T> {
    fn value(&self) -> usize { self.digits.0 * 10 + self.digits.1 }
}

type CalibrationDocument<T> = Vec<Calibration<T>>;

impl<T: CalibrationParser> Parseable for CalibrationDocument<T> {
    fn parse(s: &str) -> Option<CalibrationDocument<T>> {
        Some(
            s.split('\n')
                .filter_map(Calibration::parse)
                .collect(),
        )
    }
}

impl<T: CalibrationParser> Solution for CalibrationDocument<T> {
    fn solution(&self) -> usize { self.iter().map(Calibration::value).sum() }
}

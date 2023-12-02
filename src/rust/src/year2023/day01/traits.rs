pub trait CalibrationParser {
    fn parse_calibration(s: &str) -> Option<(usize, usize)>;
}

pub trait Solution {
    fn solution(&self) -> usize;
}

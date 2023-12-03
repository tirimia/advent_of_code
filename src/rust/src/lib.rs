pub mod year2015;
pub mod year2023;

trait Parseable: Sized {
    fn parse(s: &str) -> Option<Self>;
}

import { STAGE, sum } from "../..";

// Movement monad
type Movable<T> = {
    inner: T,
    direction: Direction,
    moved: Set<Coordinate>
};
function WithMovement<T>(t: T, starting_position: Coordinate, direction: Direction = 'N'): Movable<T> {
    return {
        inner: t,
        direction,
        moved: new Set([starting_position])
    }
}

export function part1(puzzle: Puzzle): number {

    return 0
}

export function part2(puzzle: Puzzle): number {
    return 0
}
type Direction = 'N'| 'E'| 'S'| 'W'
type Coordinate = [number, number]
type Player = { position: Coordinate, direction: Direction}
type Puzzle = {
    player: Player,
    obstacles: Set<Coordinate>
}

export async function readInputs(path: string, stage: STAGE): Promise<Puzzle> {
    const file = (await Bun.file(`${path}/${stage}`).text())
    return file.split("\n").reduce<Puzzle>((puzzle, row, row_number) => {
        row.split('').forEach((item, column_number) => {
            if (item === '#') {
                puzzle.obstacles.add([column_number, row_number]);
            } else if (item === '^') {
                puzzle.player.position = [column_number, row_number]
            }
        });
        return puzzle;
    }, { player: { position: [0,0], direction: 'N'}, obstacles: new Set()});
}

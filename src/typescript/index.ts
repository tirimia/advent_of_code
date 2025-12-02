export type STAGE = "test" | "main" | "puzzle";

export function sum(lhs: number, rhs: number): number {
  return lhs + rhs;
}

export const sort_asc = (lhs: number, rhs: number) => lhs - rhs;

type Index = number | string
type Counts = { [key: Index]: number}
export function counts<T extends Index>(list: T[]): Counts {
    return list.reduce<Counts>((accumulator, current) => {
        if (!accumulator[current]) {
            accumulator[current] = 0
        }
        accumulator[current] += 1

        return accumulator
    }, {})
}

/**
 * @argument dir always has to be {import.meta.dir}
 */
export function inputsPath(dir: string): string {
    return dir.replace("src/typescript", "inputs")
}

export function* chunks<T>(array: T[], size: number){
  for (let i = 0; i < array.length; i += size) {
    yield array.slice(i, i + size);
  }
}

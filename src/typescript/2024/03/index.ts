import { STAGE, sum } from "../..";

type Memory = string
function evaluateMul(mul: string): number {
    const [first, second] = mul.substring(4,mul.length -1 ).split(",").map(Number)
    return first * second
}

export function part1(memory: Memory): number {
    const matches = memory.matchAll(/mul\(\d+,\d+\)/g).toArray().map(match => match[0])
    return matches.map(evaluateMul).reduce(sum, 0)
}

type doDot = { idx: number, enabled: boolean}

export function part2(memory: Memory): number {
    const dosDonts: doDot[] = [{idx: 0, enabled: true}].concat(
        memory.matchAll(/(?:do|don\'t)\(\)/g).toArray()
            .map(match => ({ idx: Number(match.index), enabled: match[0] == "do()"})))
    function shouldEval(position: number): boolean {
        return dosDonts.findLast(e => e.idx < position)!.enabled
    }

    const matches = memory.matchAll(/mul\(\d+,\d+\)/g).toArray()
    return matches.filter((e) => shouldEval(e.index)).map(e => evaluateMul(e[0])).reduce(sum, 0)
}

export async function readInputs(path: string, stage: STAGE): Promise<Memory> {
    return await Bun.file(`${path}/${stage}`).text();
}

import { STAGE } from "../..";

type Level = number
type Report = Level[]
type SafeReportCount = number

function reportSafe(report: Report): boolean {
    const deltasUnsafe = report.slice(1)
        .map((num, i) => Math.abs(num - report[i])).some(val => val > 3 || val === 0);
    if (deltasUnsafe) {
        return false
    }

    const monotonic = report.slice(1)
        .map((num, i) => (num - report[i]) > 0)
        .every((val, _, deltaPositive) => val === deltaPositive[0]);
    return monotonic
}

export function part1(reports: Report[]): SafeReportCount {
    return reports.filter(reportSafe).length
}

export function part2(reports: Report[]): SafeReportCount {
    return reports.filter(r => (
        reportSafe(r) || r.some(
            (_, skipIndex) => (
                reportSafe(r.filter((_, index) => index !== skipIndex)))))).length
}

export async function readInputs(path: string, stage: STAGE): Promise<Report[]> {
    const text = await Bun.file(`${path}/${stage}`).text();
    return text
        .split("\n")
        .map(line => line.split(" ").map(l => Number(l)))
}

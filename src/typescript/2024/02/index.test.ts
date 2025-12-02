import { describe, expect, test } from "bun:test";
import { part1, part2, readInputs } from ".";
import { inputsPath } from "../..";

describe("Red-Nosed Reports", async () => {
    const baseInputPath = inputsPath(import.meta.dir);
    const testList = await readInputs(baseInputPath, "test");
    const realList = await readInputs(baseInputPath, "puzzle");

    test("Part 1", async () => {
        expect(part1(testList)).toBe(2);
        expect(part1(realList)).toBe(432);
    });
    test("Part 2", async () => {
        expect(part2(testList)).toBe(4);
        expect(part2(realList)).toBe(488);
    });
});

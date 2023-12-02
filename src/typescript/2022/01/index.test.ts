import { describe, expect, test } from "bun:test";
import { part1, part2, readInputs } from ".";

describe("Calorie Counting", async () => {
  const baseInputPath = `${import.meta.dir}/../../../../inputs/2022/01`;
  const testElves = await readInputs(baseInputPath, "test");
  const realElves = await readInputs(baseInputPath, "main");

  test("Part 1", async () => {
    expect(part1(testElves)).toBe(24000);
    expect(part1(realElves)).toBe(69281);
  });

  test("Part 2", async () => {
    expect(part2(realElves)).toBe(201524);
  });
});

import { describe, expect, test } from "bun:test";
import { part1, part2, readInputs } from ".";
import { inputsPath } from "../..";

describe("Historian Hysteria", async () => {
    const baseInputPath = inputsPath(import.meta.dir);
  const testList = await readInputs(baseInputPath, "test");
  const realList = await readInputs(baseInputPath, "puzzle");

  test("Part 1", async () => {
      expect(part1(testList)).toBe(11);
      expect(part1(realList)).toBe(2000468);
  });

  test("Part 2", async () => {
      expect(part2(testList)).toBe(31);
      expect(part2(realList)).toBe(18567089);
  });
});

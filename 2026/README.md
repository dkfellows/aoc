# Advent of Code 2026... in Tcl 9.1!
This is the code I wrote as part of the [2026 Advent of Code](https://adventofcode.com/2026). It's all written to use [Tcl 9.1](https://github.com/tcltk/tcl/releases/tag/core-9-1-0), and if it works with earlier versions, that's coincidence; I'm only _testing_ with the current release.

## [Day 1](day1): **Dusty Shed**
A warm-up where one might solve Part 2 before Part 1 by accident.

## [Day 2](day2): **Fulminating Farmland**
This is a string matching problem to start with, and then a trick.

## [Day 3](day3): **Foggy Forest**
Searching coordinates. About as far as brute force really works well enough.

## [Day 4](day4): **Perilous Pier**
Another string matching problem. The two parts are very similar.

## [Day 5](day5): **Rhythmic Factory**
A little language. A graph reachability problem.

## [Day 6](day6): **Obscured Airfield**
Manhattan distances. All the manhattan distances.

## [Day 7](day7): **Lava Flows**
> [!NOTE]
> The difficulty spikes quite a bit from here on.

My old nemesis: gaussian elimination. It really shouldn't be as hard as it is.

## [Day 8](day8): **Word Pass**
The first part is easy. The second part is a mess of triangular numbers (so that you don't have to generate a 100TB string).

## [Day 9](day9): **Peaceful Parlor**
My favourite puzzle. Projecting traces to form a hamiltonian circuit. Uses union-find to track where the sub-traces are so that it can avoid closing loops early.

## [Day 10](day10): **Icy Expanse**
Mazes constructed by superpositions. A* to solve. Needed to write a better priority queue for this.

## [Day 11](day11): **Sprawling Warehouse**
A little language again, and two evaluation schemes. The second scheme using ranges (plus normalisation) was fiddly to set up.

## [Day 12](day12): **Unfathomable Workshop**
A recursive maze. Fortunately, you can solve the components of each level by looking just at the simple solutions of the level immediately below it.

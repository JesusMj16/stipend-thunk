# stipend-thunk

A pure Haskell tool that finds the best combination of university scholarships a student can hold at once, given the rules that forbid certain pairs. It also measures how much work lazy evaluation saves compared with checking every possible combination.

## The Problem

Students who apply to several financial aid programs quickly run into rules that block some scholarships from being combined, such as two federal grants that cannot be held at the same time. The question is simple to state: which set of scholarships pays the most without breaking any rule?

Formally, this is the maximum weight independent set problem:

- There is a catalog $B$ of $n$ scholarships and a list $C$ of incompatible pairs.
- Every possible combination is generated, which is the power set $\mathcal{P}(B)$ with $2^n$ elements.
- Combinations that contain a conflict are discarded, and the one with the highest total amount wins.

## How Lazy Evaluation Helps

Haskell only computes a value when something actually needs it. Until then, the value is stored as a thunk, a promise to compute it later. In a pipeline such as `take k . filter isValidSubset . subsets`:

1. `subsets` does not build all $2^n$ lists up front. It produces them one at a time, as they are requested.
2. `filter` checks each candidate for conflicts only when the next one is needed.
3. `take k` stops the whole pipeline as soon as it has $k$ results, so the rest of the search space is never touched.

The same idea drives the goal search:

- `buscarBecasParaMeta` uses `find` to return the first valid combination that reaches a target amount, and stops there.
- `tablaBecas` is an infinite table of targets in steps of $1,000. It costs nothing until someone reads from it.
- `metasAlcanzables` walks that table with `takeWhile` and stops at the first target that can no longer be reached.

## Benchmarks

Times were measured with `System.CPUTime`, using datasets based on real scholarship programs in Mexico. The table compares a full search for the best combination, done by `bestCombination`, with searches that stop early:

| Scenario | Search space | Subsets evaluated | CPU time | Result |
| :--- | :---: | :---: | :---: | :---: |
| Full search, 4 scholarships | 16 | 16 | 0.196 ms | $9,100.00 |
| Full search, 10 scholarships | 1,024 | 1,024 | 30.249 ms | $13,450.00 |
| Full search, 14 scholarships | 16,384 | 16,384 | 539.423 ms | $16,250.00 |
| Lazy, first 5 valid out of 14 | 16,384 | 5 valid | 0.017 ms | 5 valid |
| Lazy, $2,000 target with 22 scholarships | 4,194,304 | fewer than 10 | 0.025 ms | Found |

Each extra scholarship doubles the cost of guaranteeing the best answer. Going from 10 to 14 scholarships already makes the full search about 18 times slower. The lazy searches barely notice the size of the catalog. With 22 scholarships there are more than four million combinations, yet a combination that reaches $2,000 shows up in a fraction of a millisecond because the search ends at the first match.

Exact times depend on the machine and on GHC's state at the moment of the run, so the numbers above are best read as orders of magnitude.

## Limitations and Future Work

`bestCombination` runs in $O(2^n)$ time because it has to look at every valid combination before it can be sure it found the best one. Laziness does not help here. With 50 scholarships there would be more than $1.12 \times 10^{15}$ combinations, far beyond what an exhaustive search can handle.

Two improvements are planned to support larger catalogs:

- Prune branches during the recursion as soon as a conflict appears, so invalid combinations are never generated in the first place.
- Split the incompatibility graph into connected components and solve each independent group separately with dynamic programming.

## Repository Structure

The project has no external dependencies. It only uses the standard `base` library.

```text
stipend-thunk/
├── src/
│   └── StipendThunk.hs   # Data types, recursion, conflict filtering and goal search
├── test/
│   ├── Datasets.hs       # Scholarship catalogs from 4 to 22 entries and their conflicts
│   └── Benchmarks.hs     # CPU time comparison between full and lazy evaluation
└── lab/
    └── Laboratorio.hs    # Automated unit and integration tests
```

## Running the Project

To run the test suite:

```bash
ghci src/StipendThunk.hs test/Datasets.hs lab/Laboratorio.hs
```

Then run `Main.main` inside GHCi.

To reproduce the benchmarks:

```bash
ghci src/StipendThunk.hs test/Datasets.hs test/Benchmarks.hs
```

Then run `Benchmarks.runBenchmarks` inside GHCi.

## Requirements

- GHC 9.10 or later.

# Notes

I will be taking notes here on each of the puzzles their style and overall dfficulty.

## Day 1: Dusty Shed

**Type: Frequency map**

*Difficulty: ★☆☆☆☆*

### Description:

Given a list of IDs, find the product of the 3 most common. Part 2 asks for the 3 least common.

### Notes:

Simple just find frequencies and order them.

## Day 2: Fulminating Farmland

**Type: Candyland**

*Difficulty: ★☆☆☆☆*

### Description:

Given a repeating candyland board and a color sequence (a program) to traverse, how far does the sequence take you. Part 2 asks you to rearrange the sequence for most distance.

### Notes:

Relatively simple part 1 to move the robot.

Somewhat unergonomic part 2 for a functional language at least within my knowledge.
Optimization problem reducable with some simple observations such that all options need not be tried.

**Further reflection:**

Upon further reflection part 2 is just asking for a sort which would be significantly more ergonomic.
With strong typing this sort would be trivial.
This modified approach is implimented in [day2_p2_rev.hs](days/day2/day2_p2_rev.hs)

## Day 3: Foggy Forest

**Type: Geometry**

*Difficulty: ★★☆☆☆*

### Description:

Given a grid of points find count of axis aligned squares. Part 2 allows all rotations of squares.

### Notes:

Part 1 was not terrible to check every possible location in reasonable time.

Part 2 checking every possible location and orentation took quite awhile. I'm sure there has to be a better method but I can not think of one at the moment.
I suspect this compute time came due to haskell indexing being slow.

## Day 4: Perilous Pier

**Type: Minimum divisor of a string**

*Difficulty: ★☆☆☆☆*

### Description:

Given a list of color sequences incuding wildcards find length of the smallest sequence that could be cycled to equal the given sequence. Part 2 asks to treat the list of sequences as one big sequence.

### Notes:

Part 1 had some interesting list reshaping to check every nth color, but quite simple otherwise.

Part 2 didn't introduce anything else or throw any wrenches, can still use the same functions as before.


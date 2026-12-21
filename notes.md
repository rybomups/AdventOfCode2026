# Notes

I will be taking notes here on each of the puzzles their style and overall dfficulty.

## Day 1: Dusty Shed

**Type: Frequency map**

*Difficulty: ★☆☆☆☆*

### Description:

Given a list of IDs, find the product of the 3 most common.

Part 2 asks for the 3 least common.

### Notes:

Simple just find frequencies and order them.

## Day 2: Fulminating Farmland

**Type: Candyland**

*Difficulty: ★☆☆☆☆*

### Description:

Given a repeating candyland board and a color sequence (a program) to traverse, how far does the sequence take you.

Part 2 asks you to rearrange the sequence for most distance.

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

Given a grid of points find count of axis aligned squares.

Part 2 allows all rotations of squares.

### Notes:

Part 1 was not terrible to check every possible location in reasonable time.

Part 2 checking every possible location and orentation took quite awhile. I'm sure there has to be a better method but I can not think of one at the moment.
I suspect this compute time came due to haskell indexing being slow.

## Day 4: Perilous Pier

**Type: Minimum divisor of a string**

*Difficulty: ★☆☆☆☆*

### Description:

Given a list of color sequences, incuding wildcards, find length of the smallest sequence that could be cycled to equal the given sequence.

Part 2 asks to treat the list of sequences as one big sequence.

### Notes:

Part 1 had some interesting list reshaping to check every nth color, but quite simple otherwise.

Part 2 didn't introduce anything else or throw any wrenches, can still use the same functions as before.

## Day 5: Rhythmic Factory

**Type: State space analysis**

*Difficulty: ★★★☆☆*

### Description:

Given a set of special buttons on a microwave, how many values can you reach with at most 3 button presses.

Part 2 unbounded the cap on how many buttons could be pressed, but constrained the buttons to only work if the result is no more than 4 digits long.

### Notes:

Advanced parsing seems to be tricky in Haskell. I'll look into that.

For part 1, there are few enough combinations up to length 3 that I tried them all then deduped and sumed.

For part 2, I expressed the application of buttons recursively and didn't preceede with any branches that the value had already been seen, recording all seen values to be summed. I had difficulty expressing the recursive function.

## Day 6: Obscured Airfield

**Type: Graph**

*Difficulty: ★★★★☆*

### Description:

Given an adjacency list of a square shaped graph find the center-most value.

For part 2, given coordinates of 3 nodes, find the coordinates of node `2026`.

### Notes:

For part 1, we can parse the singly linked adjacency list into a doubly linked adjacency list, then compute the distances from the edge for every node. Our answer has the highest distance. This took me some trouble to impliment.

For part 2, the intersection of the coords that are the coorisponding manhatten distance from each of the given coordinates should be the requested node.
This method does not produce enough information to solve this part, it gives 9 answers since the three points are not positioned correctly to triangulate.
You need to compute more reference points from the few that are given.

This problem took me too long and much difficulty to figure out.

## Day 7: Lava Flows

**Type: Constraint Solving**

*Difficulty: ★★★★☆*

### Description:

Given a list of relatively determined locations find the coordinate of the location named `SHOVEL`.

Part 2 asks for the coordinate of `X`

### Notes:

Part 1 seems to be mostly a parsing problem, once a nice map and arithmetic data type are established the actual computation is just a simple recursive function. I had little difficulty implimenting.

Part 2 has a interesting case as it requires locations that are not directly defined, so something needs to be implimented to take advantage of implicit definitions.
I am resigning completion of part 2 for now, it has proved more difficult than anticipated. It will be revisited.

## Day 8: Word Pass

**Type: String Expansion Math Puzzle**

*Difficulty: ★★☆☆☆*

### Description:

Given a seed string and rules for expanding it, compute a requested substring.

For part 2, offset the substring 100 trillion places

### Notes:

It was pretty obvious this would be one of the questions you will need to do by not doing the literal expansion, so I worked out some math and then implimented it. I sought to determine the orgin of a given index character, an operation I could repeat until the index is within the seed. This approach worked well.

Since I planned for the twist that I knew was going to come, only minor modifications needed to be made to accommodate larger numbers for part 2. The function `findBin` was improved for part 2 since it was brute forcing the computation and it was making the program really slow.

## Day 9: Peaceful Parlor

**Type: Sudoku**

*Difficulty: ★★★☆☆*

### Description:

Given a damaged circuit board, determine as many missing traces as you can. What is the score of the partially repaired board?

For part 2, repair the board such that the traces form a single loop. What is the score of the complete board?

### Notes:

I decided what each tile should become based on its neighbors then continued until no more changes were possible.

I'll come back to part 2.

## Day 10: Icy Expanse

**Type: Maze Solving**

*Difficulty: ★★★★☆*

### Description:

Given a sequence of mazes determine the minimum number of moves to get every robot in the maze to saftey, then find the product of all the mazes.

For part 2, all the robots in the same maze move at the same time in a instructed direction. What is the product of the minimum number of moves to solve each maze.

### Notes:

Once all the mazes are strongly typed and all starting points are recorded, they can all be solved with bfs and the score recorded.

I'll come back to part 2.

## Day 11: Sprawling Warehouse

**Type: Interpreter**

*Difficulty: ★★☆☆☆*

### Description:

Given a one register program, what is the state of the register after running the program seeding the value of `2026`?

For part 2, how many numbers, when run through the program, produce `2026`?

### Notes:

Just write an interpreter.

Reversing the program should yeild all the answers. New numbers are produced when a number approaching a conditional fails the condition but the number produced by the reversed op should pass. Original approach took too long optimization nessassary.


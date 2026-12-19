import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List (groupBy)
import Data.Array
import qualified Data.Set as Set
import qualified Data.Sequence as Seq
import Data.Sequence (Seq ( .. ), (|>))
import Data.Maybe (fromMaybe)

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let mazes = map parseMaze $ splitOnEmptyLine f

    let score = foldl (*) 1
              $ map (\(maze,starts) -> sum $ map (solveMaze maze) starts)
                mazes

    putStrLn $ "Product of instructions for each region = " ++ show score

    return ()

-- ====================================

-- The maze and list of starting locations
type Labyrinth = (Array (Int, Int) Tile, [(Int, Int)])

type Maze = Array (Int, Int) Tile

data Tile = Path | Wall | Target
    deriving (Eq, Show)

parseTile :: Char -> Tile
parseTile '.' = Path
parseTile '@' = Path
parseTile '#' = Wall
parseTile 'S' = Target
parseTile c   = error $ "Unknown tile char: " ++ show c

findStarts :: (Int, Int) -> String -> [(Int, Int)]
findStarts _     []       = []
findStarts (y,x) ('@':s)  = (y,x) : findStarts (y,x+1) s
findStarts (y,_) ('\n':s) = findStarts (y+1,0) s
findStarts (y,x) (_:s)    = findStarts (y,x+1) s

parseMaze :: String -> Labyrinth
parseMaze s = let ls = lines s
                  xLen = length (ls !! 0)
                  yLen = length ls
              in ( listArray ((0,0), (yLen-1,xLen-1))
                 $ map parseTile
                 $ concat ls
                 , findStarts (0,0) s)

splitOnEmptyLine :: String -> [String]
splitOnEmptyLine = map unlines
                 . filter (/=[""])
                 . groupBy (\a b -> not (null a) && not (null b))
                 . lines

-- Returns the distance traveled
solveMaze :: Maze -> (Int, Int) -> Int
solveMaze m start = bfs (Seq.singleton (start, 0)) (Set.singleton start)
    where neighbors :: (Int, Int) -> [(Int, Int)]
          neighbors (y,x) = filter ((/=Wall) . fromMaybe Wall . index2DArray m) [(y+dy,x+dx) | dx <- [-1..1]
                                                                                             , dy <- [-1..1]
                                                                                             , abs(dx) + abs(dy) == 1]
          bfs :: Seq.Seq ((Int, Int), Int) -> Set.Set (Int, Int) -> Int
          bfs Seq.Empty s = error $ "bfs failed: could not find Target" ++ show s
          bfs ((curr, dist) :<| queue) seen = let unseen = filter (`Set.notMember` seen) $ neighbors curr
                                                  seen'  = foldr Set.insert seen unseen
                                                  queue' = foldl (\q n -> q |> (n, dist + 1)) queue unseen
                                              in if index2DArray m curr == Just Target
                                                 then dist
                                                 else bfs queue' seen'

index2DArray :: Array (Int,Int) e -> (Int,Int) -> Maybe e
index2DArray arr idx@(y,x)
    | y >= lowY && y <= hiY
      && x >= lowX && x <= hiX = Just (arr ! idx)
    | otherwise                = Nothing
    where ((lowY,lowX), (hiY,hiX)) = bounds arr



-- ====================================

main :: IO ()
main = do
    args <- getArgs; progName <- getProgName
    case args of
        (fileName:_) -> do
            fileExists <- doesFileExist fileName
            if fileExists then do
                fileContents <- readFile fileName
                putStrLn $ "Opened file: " ++ fileName
                putStrLn ""; day_program fileContents; putStrLn ""
            else do
                putStrLn $ "File " ++ fileName ++ " does not exist."

        _            -> putStrLn $ "Usage: " ++ progName ++ " <filename>"


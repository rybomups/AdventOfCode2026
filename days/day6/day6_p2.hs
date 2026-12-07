import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import qualified Data.Map as Map
import qualified Data.Set as Set
import qualified Data.Sequence as Seq
import Data.Sequence (Seq ( .. ), (|>))
import Data.Maybe (fromMaybe)
import Data.List (intersect)

-- ====================================

-- Real Values
givens :: [(Int, (Int, Int))]
givens = [(1, (47, 30)),
          (2, (29, 59)),
          (3, (56, 35))]
targetNode :: Int
targetNode = 2026

-- Example Values
-- givens :: [(Int, (Int, Int))]
-- givens = [(1, (11, 20)),
--           (2, (10, 22)),
--           (3, (12, 20))]
-- targetNode :: Int
-- targetNode = 7

day_program :: String -> IO ()
day_program f = do
    let grid = computeDistance $ parseGrid $ lines f

    -- Add more reference points
    let givens' = computeMoreCoords grid givens

    let ans = triangulateNode grid givens' targetNode

    putStrLn $ "Position of node " ++ show targetNode ++ " is " ++ show ans

    return ()

-- ====================================

-- Stroed as an ajacency list of node to connecting nodes and depth from edge
type Grid = Map.Map Int ([Int], Int)

-- -1 is used to denote undecided depth
parseGrid :: [String] -> Grid
parseGrid [] = Map.empty
parseGrid (fir:rst) = mapInsert from' (toList, -1)
                    $ insertBackRefs toList
                    $ parseGrid rst
    where (from, to) = break (=='-') fir
          from' = read from
          toList = map read $ splitOn ',' $ drop 1 to :: [Int]
          mapInsert = Map.insertWith (\(xs,_) (xs',d') -> (xs ++ xs', d'))
          -- Since it is provided as a singly linked adj list
          insertBackRefs :: [Int] -> Grid -> Grid
          insertBackRefs [] m     = m
          insertBackRefs (x:xs) m = mapInsert x ([from'], -1)
                                  $ insertBackRefs xs m

splitOn :: Char -> String -> [String]
splitOn _ ""    = []
splitOn delim s = case break (==delim) s of
                    (chunk, "")     -> [chunk]
                    (chunk, _:rest) -> chunk : splitOn delim rest

computeDistance :: Grid -> Grid
computeDistance grid = converge internalDistance
                     $ firstDistance grid
    where firstDistance :: Grid -> Grid
          firstDistance m = Map.map (\(xs,d) -> if length xs < 4 then (xs,0) else (xs,d)) m
          internalDistance :: Grid -> Grid
          internalDistance m = Map.map (\(xs,d) -> if d < 0
                                                   then let minArround = minimum
                                                                       $ ((maxBound :: Int):)
                                                                       $ filter (>=0)
                                                                       $ map ( snd
                                                                             . fromMaybe ([],-2)
                                                                             . (`Map.lookup` m))
                                                                       $ xs
                                                        in if minArround == (maxBound :: Int)
                                                           then (xs, d)
                                                           else (xs, 1 + minArround)
                                                   else (xs,d)
                                       ) m

-- Keep applying a function until no change
converge :: (Eq a) => (a -> a) -> a -> a
converge f a
    | a == a'   = a
    | otherwise = converge f a'
    where a' = f a

-- bfs for distance
-- node id -> node id -> distance
nodeDistance :: Grid -> Int -> Int -> Int
nodeDistance m start target = bfs (Seq.singleton (start, 0)) (Set.singleton start)
    where neighbors :: Int -> [Int]
          neighbors v = fst $ Map.findWithDefault ([],0) v m
          bfs :: Seq.Seq (Int, Int) -> Set.Set Int -> Int
          bfs Seq.Empty _ = error "Failed to bfs"
          bfs ((curr, dist) :<| queue) seen = let unseen = filter (`Set.notMember` seen) $ neighbors curr
                                                  seen'  = foldr Set.insert seen unseen
                                                  queue' = foldl (\q n -> q |> (n, dist + 1)) queue unseen
                                              in if curr == target
                                                 then dist
                                                 else bfs queue' seen'

coordsAtDistance :: (Int, Int) -> Int -> [(Int, Int)]
coordsAtDistance (x, y) d = [(x + dx, y + dy) | dx <- [-d..d]
                                              , dy <- [-d..d]
                                              , abs(dx) + abs(dy) == d]

triangulateNode :: Grid -> [(Int, (Int, Int))] -> Int -> Maybe (Int, Int)
triangulateNode m refs targ = headIfOnly
                            $ foldl1 intersect
                            $ map (uncurry coordsAtDistance)
                            $ zip (map snd refs)
                            $ map (nodeDistance m targ . fst)
                              refs
    where headIfOnly :: [a] -> Maybe a
          headIfOnly []     = Nothing
          headIfOnly (x:[]) = Just x
          headIfOnly _      = Nothing

computeMoreCoords :: Grid -> [(Int, (Int, Int))] -> [(Int, (Int, Int))]
computeMoreCoords m refs = map (\(x, y) -> (x, fromMaybe (0,0) y))
                         $ filter ((/=Nothing) . snd)
                         $ (zip <*> map (triangulateNode m refs)) 
                           nodes
    where nodes = Map.keys m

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


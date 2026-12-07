import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import qualified Data.Map as Map
import Data.Maybe (fromMaybe)
import Data.Ord (comparing)
import Data.List (maximumBy)

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let grid = computeDistance $ parseGrid $ lines f
    let ans = fst $ maximumBy (comparing (snd . snd)) $ Map.toList grid

    _ <- mapM print $ Map.toList grid
    putStrLn $ "Middle value of the grid = " ++ show ans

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
                                                                             . ((flip Map.lookup) m))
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


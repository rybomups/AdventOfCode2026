import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List ((!?))

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let forest = map (map mapPos_from) $ lines f
    let ans = countSquares forest

    putStrLn $ "Map contains " ++ show ans ++ " squares"

    return ()

-- ====================================

data MapPos = Ground | Tree
            deriving (Eq)

mapPos_from :: Char -> MapPos
mapPos_from '.' = Ground
mapPos_from '#' = Tree
mapPos_from _   = error "Bad MapPos char"

type Forest = [[MapPos]]

-- Look at every position check all squares that position could be the top left corner of
countSquares :: Forest -> Int
countSquares f = sum $ map countAtPos [(x, y) | x <- [0..maxSize-1]
                                              , y <- [0..maxSize-1]]
    where countAtPos pos@(x,y) = sum
                               $ map (fromEnum . isSquare f pos)
                               $ filter (\(dx,dy) -> isTree f (x+dx,y+dy))
                               [(dx,dy) | dx <- [1..maxSize-x-1]
                                        , dy <- [0..maxSize-y-1]]
          maxSize = length f

-- Check if given (x,y) is the top left corner of a square definded by a vector
isSquare :: Forest -> (Int, Int) -> (Int, Int) -> Bool
isSquare f (x, y) (dx, dy) = all (isTree f) [(x,y), (x+dx,y+dy), (x+dy,y-dx), (x+dx+dy,y-dx+dy)]

isTree :: Forest -> (Int, Int) -> Bool
isTree f (x, y) = (f !? y >>= (!? x)) == Just Tree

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


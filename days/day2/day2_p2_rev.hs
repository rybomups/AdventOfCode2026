import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List (sort)

-- ====================================

-- Note: This is a revision to day2_p2 after I realized that the solution could be much simpler

day_program :: String -> IO ()
day_program f = do
    let program = getBestSequence $ map way_color_from $ (lines f) !! 0
    let ans = foldl moveRobot 0 program

    putStrLn $ "Distance traveled = " ++ show ans

    return ()

-- ====================================

way_order :: [WayColor]
way_order = [Red, Orange, Yellow, Green, Blue, Violet]

-- Observe: next best move would either be the same char or next lowest char
-- the first best move is the first color in way_order
-- This is just an enum sort

-- Ordered as we want to appear in best sequence
data WayColor = Red
              | Violet
              | Blue
              | Green
              | Yellow
              | Orange
              deriving (Eq, Ord)

way_color_from :: Char -> WayColor
way_color_from 'r' = Red
way_color_from 'o' = Orange
way_color_from 'y' = Yellow
way_color_from 'g' = Green
way_color_from 'b' = Blue
way_color_from 'v' = Violet
way_color_from _   = error "Bad WayColor char"

-- With strong typing the gathering of best sequence can be easy
getBestSequence :: [WayColor] -> [WayColor]
getBestSequence = sort

-- Need to skip the first character on every call so offset
moveRobot :: Int -> WayColor -> Int
moveRobot pos = moveTo way_order (pos + 1)

moveTo :: [WayColor] -> Int -> WayColor -> Int
moveTo waypoints pos instr
    | instr == currChar = pos
    | otherwise         = moveTo waypoints (pos + 1) instr
    where currChar = waypoints !! (pos `mod` (length waypoints))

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


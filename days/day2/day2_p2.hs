import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List (mapAccumL, group, sort, elemIndex)
import qualified Data.Map as Map

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let program = getBestSequence $ (lines f) !! 0
    let ans = foldl moveRobot 0 program

    putStrLn $ "Distance traveled = " ++ show ans

    return ()

-- ====================================

way_order :: String
way_order = "roygbv"

-- Observe: next best move would either be the same char or next lowest char
-- first best move is the first char in way_order
getBestSequence :: String -> String
getBestSequence instr_seq = snd $ mapAccumL (nextBestInstr way_order) (freqs instr_seq, way_order !! 0) [1..(length instr_seq)]

-- Weird signiture to work with mapAccumL
nextBestInstr :: String -> (Map.Map Char Int, Char) -> Int -> ((Map.Map Char Int, Char), Char)
nextBestInstr waypoints (choices, lastInstr) _ =
    case Map.lookup lastInstr choices of
        Just val -> if val > 0 then
                        ((Map.adjust (+ (-1)) lastInstr choices, lastInstr), lastInstr)
                    else
                        tryNextChar
        Nothing  -> tryNextChar

    where tryNextChar = nextBestInstr waypoints (choices, nextChar) 0
          nextChar = case elemIndex lastInstr waypoints of
                        Just i  -> waypoints !! ((i - 1) `mod` (length waypoints))
                        Nothing -> error $ "Bad instruction character " ++ (show lastInstr)

freqs :: String -> Map.Map Char Int
freqs = Map.fromList
      . map (\xs -> (xs !! 0, length xs))
      . group
      . sort

-- Need to skip the first character on every call so offset
moveRobot :: Int -> Char -> Int
moveRobot pos = moveTo way_order (pos + 1)

moveTo :: String -> Int -> Char -> Int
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


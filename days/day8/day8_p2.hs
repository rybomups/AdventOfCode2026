import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List (find)
import Data.Maybe (fromMaybe)

-- ====================================

passOff :: Integer
passOff = 100_000_000_000_000

day_program :: String -> IO ()
day_program f = do
    let (seed, passStart, passLen) = parseInput f
    let (idxStart, idxEnd) = (passStart - 1 + passOff, passStart + passLen - 2 + passOff)

    let ans = map (determineChar seed) [idxStart..idxEnd]

    putStrLn $ "The password is " ++ ans

    return ()

-- ====================================

parseInput :: String -> (String, Integer, Integer)
parseInput s = let l = lines s
               in ( parseSeed (l !! 0)
                  , parsePass (l !! 1)
                  , parsePass (l !! 2))
    where parseSeed str = words str !! 1
          parsePass str = read $ words str !! 2

-- Finds the step number that a given index is from
-- This is brute forced making it slow. Need to find a math way of determining
findBin :: Int -> Integer -> Integer
findBin n i = fromMaybe (-1)
            $ find (\k -> findBaseOfBin n k > i)
              [0..]

findBaseOfBin :: Int -> Integer -> Integer
findBaseOfBin n k = toInteger n + k * (k + 1) `div` 2

determineChar :: String -> Integer -> Char
determineChar seed i
    | i < toInteger n = seed !! fromIntegral i
    | otherwise = let k = findBin n i
                      idx = 2 * k - 2 - i + findBaseOfBin n (k - 1)
                  in if idx < toInteger n
                     then seed !! fromIntegral idx
                     else determineChar seed idx
    where n = length seed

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


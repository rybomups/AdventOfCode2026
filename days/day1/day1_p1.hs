import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List (group, sort, sortOn)

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let freqs = sortOn snd $ frequencies $ map read $ lines f :: [(Int, Int)]
    let ans = product $ map fst $ take 3 $ reverse freqs

    print ans
    return ()

-- ====================================

frequencies :: (Ord a) => [a] -> [(a, Int)]
frequencies = map (\xs -> (head xs, length xs)) . group . sort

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


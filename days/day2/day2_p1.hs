import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let program = (lines f) !! 0
    let ans = foldl moveRobot 0 program

    putStrLn $ "Distance traveled = " ++ show ans

    return ()

-- ====================================

-- Need to skip the first character on every call so offset
moveRobot :: Int -> Char -> Int
moveRobot pos = moveTo "roygbv" (pos + 1)

-- waypoint order -> pos -> instruction -> new pos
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


import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import qualified Data.Map as Map

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let instrs = parseInstructions $ lines f
    let ans = computeLocation instrs "X"

    putStrLn $ "X is at " ++ show ans

    putStrLn "This part is uncompleted"

    return ()

-- ====================================

-- Direct definitions, Implicit definitions (back references)
type Instructions = (Map.Map String Location, Map.Map String Location)

data Location = Absolute (Int, Int)
              | Relative String (Int, Int)
              | Between String String
              deriving (Show)

parseInstructions :: [String] -> Instructions
parseInstructions [] = (Map.empty, Map.empty)
parseInstructions (s:rst) = let (name, rest) = splitAt 2 $ words s
                                name' = name !! 0
                                (others, backs) = parseInstructions rst
                                loc = parseLocation $ unwords rest
                                defInstrs = Map.insert name' loc others
                            in case loc of
                                Relative p (x, y) -> (defInstrs, Map.insert p (Relative name' (-x,-y)) backs)
                                _                 -> (defInstrs, backs)

parseLocation :: String -> Location
parseLocation ('a':'t':' ':s) = let (x,y) = break (==',') s
                                in Absolute (read x, read $ drop 1 y)
parseLocation ('b':'e':'t':'w':'e':'e':'n':' ':s) = let ss = words s
                                                    in Between (ss !! 0) (ss !! 2)
parseLocation s = let ss = words s
                      (x, y) = break (==',') $ ss !! 0
                      pos = (readSignedInt x, readSignedInt $ drop 1 y)
                  in Relative (ss !! 2) pos

readSignedInt :: String -> Int
readSignedInt ('+':i) = read i
readSignedInt i = read i

computeLocation :: Instructions -> String -> (Int, Int)
computeLocation ins@(instrs, backs) target = case Map.lookup target instrs of
    Just (Absolute pos) -> pos
    Just (Relative s (dx, dy)) -> let (x, y) = computeLocation ins s
                                  in (x + dx, y + dy)
    Just (Between p1 p2) -> let (x1, y1) = computeLocation ins p1
                                (x2, y2) = computeLocation ins p2
                            in (x1 + (x2-x1) `div` 2, y1 + (y2-y1) `div` 2)
    Nothing -> error $ "Can't find how to make " ++ target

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


import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.Char (isDigit)
import Numeric (showOct)
import qualified Data.Set as Set

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let buttons = map parseButton $ words f
    let vals = getReachableValues Set.empty buttons 0
    let ans = sum $ Set.toList vals

    print ans

    return ()

-- ====================================

data Button = Append  Int
            | Mult    Int
            | Div     Int
            | Replace Int Int
            | Octal
            | Backspace
            deriving (Show)

parseButton :: String -> Button
parseButton ('[':'*':v) = Mult $ read $ init v
parseButton ('[':'/':v) = Div  $ read $ init v
parseButton "[oct]"     = Octal
parseButton "[bksp]"    = Backspace
parseButton ('[':str)   = let (val, rest) = break (not . isDigit) str
                          in case rest of
                                ('-':'>':val2) -> Replace (read val) (read $ init val2)
                                "]"            -> Append $ read val
                                _              -> error "Bad button"
parseButton _ = error "Bad button"

execButton :: Int -> Button -> Int
execButton i (Append v)    = i * 10 + v
execButton i (Mult v)      = i * v
execButton i (Div v)       = i `div` v
execButton i (Replace f t) = read $ replace (show f !! 0) (show t !! 0) $ show i
execButton i Octal         = read $ showOct i ""
execButton i Backspace     = case init $ show i of
                                ""  -> 0
                                str -> read str

getReachableValues :: Set.Set Int -> [Button] -> Int -> Set.Set Int
getReachableValues set buts i
    | Set.member i set = set
    | otherwise        = foldl applyGetReachableValues (Set.insert i set) buts

    where applyGetReachableValues :: Set.Set Int -> Button -> Set.Set Int
          applyGetReachableValues set but = Set.union set
                                          $ getReachableValues set buts
                                          $ safeExecButton but
          -- Cap the max place values to 4
          safeExecButton :: Button -> Int
          safeExecButton  b = let i' = execButton i b
                              in if (i' `div` 10000) > 0 then i else i'

replace :: Char -> Char -> String -> String
replace from to = map (\c -> if c == from then to else c)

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


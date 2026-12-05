import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List (nub)
import Data.Char (isDigit)
import Numeric (showOct)

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let buttons = map parseButton $ words f
    let comb = combinations 3 buttons
    let ans = sum $ nub $ map (foldl execButton 0) comb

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

replace :: Char -> Char -> String -> String
replace from to = map (\c -> if c == from then to else c)

combinations :: Int -> [a] -> [[a]]
combinations 0 _      = [[]]
combinations _ []     = []
combinations k xs = concatMap (\x -> map (x:) $ combinations (k - 1) xs) xs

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


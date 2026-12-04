import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List (transpose, find)
import Data.Char (isSpace)

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let barcode = map toColor $ filter (not . isSpace) f
    case minInstructions barcode of
        Nothing  -> putStrLn "Can't find solution"
        Just ans -> putStrLn $ "Total required instrucions = " ++ show ans

    return ()

-- ====================================

data Color = Red | Orange | Yellow | Green | Blue | Violet | Wild
             deriving (Eq)

toColor :: Char -> Color
toColor 'r' = Red
toColor 'o' = Orange
toColor 'y' = Yellow
toColor 'g' = Green
toColor 'b' = Blue
toColor 'v' = Violet
toColor '?' = Wild
toColor _   = error "Unknown Color"

minInstructions :: [Color] -> Maybe Int
minInstructions []      = Nothing
minInstructions barcode = fmap fst
                        $ find snd
                        $ (zip <*> map (\x -> isValidInstrLen x barcode))
                        [1..length barcode]

isValidInstrLen :: Int -> [Color] -> Bool
isValidInstrLen l = all (allSameColor Wild)
                  . transpose
                  . reshape l

allSameColor :: Color -> [Color] -> Bool
allSameColor _ []     = True
allSameColor c (x:xs) = let col = if c == Wild then x else c
                        in (x == col || x == Wild) && allSameColor col xs

reshape :: Int -> [a] -> [[a]]
reshape _ [] = []
reshape n xs
    | n <= 0    = error "Row length must be positive"
    | otherwise = let (row, rest) = splitAt n xs
                  in row : reshape n rest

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


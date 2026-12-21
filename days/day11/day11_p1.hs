import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let program = map parseInstruction $ lines f

    -- _ <- mapM print program

    let ans = foldl runInstruction 2026 program

    putStrLn $ "Location ID = " ++ show ans

    return ()

-- ====================================

data Instruction = Instr Operation Condition
    deriving (Show)

data Operation = Add Int
               | Sub Int
    deriving (Show)

data Condition = GreaterThan Int
               | LessThan Int
               | Unconditional
    deriving (Show)

parseInstruction :: String -> Instruction
parseInstruction s = let word      = words s
                         oper      = (word !! 3) !! 0
                         operInt   = read $ if oper == '+' then word !! 4
                                                           else word !! 2
                         cond      = (word !! 7) !! 0
                         condInt   = read $ word !! 8
                         condition = if length word > 5
                                     then case cond of
                                              '>' -> GreaterThan condInt
                                              '<' -> LessThan condInt
                                              _   -> error "Bad conditional"
                                     else Unconditional
                     in case oper of
                            '+' -> Instr (Add operInt) condition
                            '-' -> Instr (Sub operInt) condition
                            _   -> error "Bad operation"

runInstruction :: Int -> Instruction -> Int
runInstruction acc (Instr instr cond) = case cond of
                                            GreaterThan i -> if acc > i then exec
                                                                        else acc
                                            LessThan i    -> if acc < i then exec
                                                                        else acc
                                            Unconditional -> exec
    where exec = case instr of
                     Add i -> acc + i
                     Sub i -> i - acc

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


import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.List (nub)

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let program = map parseInstruction $ lines f

    -- _ <- mapM print program

    let ans = foldr undoInstruction [2026] program

    putStrLn $ show (length ans) ++ " Location IDs produce 2026"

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

-- TODO: Optimize this
undoInstruction :: Instruction -> [Int] -> [Int]
undoInstruction (Instr op cond) accs = concatMap reverseInstr accs
    where exec acc = case op of
                         Add i -> acc - i
                         Sub i -> i - acc
          checkCond :: Int -> Bool
          checkCond acc = case cond of
                              GreaterThan i -> acc > i
                              LessThan i    -> acc < i
                              Unconditional -> True
          reverseInstr :: Int -> [Int]
          reverseInstr acc = case (checkCond acc, checkCond $ exec acc) of
                                 (True, True)   -> [exec acc]
                                 (True, False)  -> []
                                 (False, True)  -> [acc, exec acc]
                                 (False, False) -> [acc]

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


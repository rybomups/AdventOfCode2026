import System.Environment (getArgs, getProgName)
import System.Directory (doesFileExist)
import Data.Array

-- ====================================

day_program :: String -> IO ()
day_program f = do
    let grid = deduceTraces $ parseTiles $ lines f

    -- _ <- mapM print $ assocs grid

    putStrLn $ "Microseconds to print partially-repaired board " ++ (show $ scoreBoard grid)

    return ()

-- ====================================

type Grid = Array (Int, Int) Tile

data Tile = Wall
          | Empty
          | Trace Wire
          deriving (Show, Eq)

data Wire = Vert
          | Horz
          | BelowRight
          | BelowLeft
          | AboveRight
          | AboveLeft
          deriving (Show, Eq)

parseTile :: Char -> Tile
parseTile '#' = Wall
parseTile '.' = Empty
parseTile '|' = Trace Vert
parseTile '-' = Trace Horz
parseTile 'F' = Trace BelowRight
parseTile '7' = Trace BelowLeft
parseTile 'L' = Trace AboveRight
parseTile 'J' = Trace AboveLeft
parseTile c   = error $ "Invalid tile: " ++ show c

tileValue :: Tile -> Int
tileValue Wall  = 0
tileValue Empty = 0
tileValue (Trace Vert)       = 2
tileValue (Trace Horz)       = 3
tileValue (Trace BelowRight) = 5
tileValue (Trace BelowLeft)  = 7
tileValue (Trace AboveRight) = 11
tileValue (Trace AboveLeft)  = 13

parseTiles :: [String] -> Grid
parseTiles s = let xLen = length (s !! 0)
                   yLen = length s
               in listArray ((0,0), (xLen-1,yLen-1))
                $ map parseTile
                $ concat s

scoreTile :: (Int, Int) -> Tile -> Int
scoreTile (y,x) t = (1 + y + 1000 * x) * tileValue t

scoreBoard :: Grid -> Int
scoreBoard g = foldl (flip ((+) . (uncurry scoreTile))) 0 $ assocs g

deduceTraces :: Grid -> Grid
deduceTraces g = case _deduceTraces g (0,0) of
                     [] -> g
                     changes -> deduceTraces $ g // changes

data Dir = R | U | L | D
data ThreeState = On | Off | HiZ
    deriving (Eq)

_deduceTraces :: Grid -> (Int, Int) -> [((Int,Int), Tile)]
_deduceTraces g pos@(y,x)
    | x > maxX = _deduceTraces g (y+1,0)
    | y > maxY = []
    | currTile /= Empty = go
    | otherwise = case decideTile of
                      Just tile -> (pos,tile) : go
                      Nothing -> go
    where currTile = g ! pos
          (maxY, maxX) = snd $ bounds g
          go = _deduceTraces g (y,x+1)
          decideTile :: Maybe Tile
          -- TODO: Issue characterizing this properly empty spaces act as a maybe more than a yes or no
          decideTile = let connections = (connects R, connects U, connects L, connects D)
                       in if twoOnOrTwoOff $ tupToList connections
                          then case connections of
                                   (_, On, _, On)   -> Just $ Trace Vert
                                   (Off, _, Off, _) -> Just $ Trace Vert

                                   (On, _, On, _)   -> Just $ Trace Horz
                                   (_, Off, _, Off) -> Just $ Trace Horz

                                   (On, On, _, _)   -> Just $ Trace AboveRight
                                   (_, _, Off, Off) -> Just $ Trace AboveRight

                                   (_, On, On, _)   -> Just $ Trace AboveLeft
                                   (Off, _, _, Off) -> Just $ Trace AboveLeft

                                   (On, _, _, On)   -> Just $ Trace BelowRight
                                   (_, Off, Off, _) -> Just $ Trace BelowRight

                                   (_, _, On, On)   -> Just $ Trace BelowLeft
                                   (Off, Off, _, _) -> Just $ Trace BelowLeft

                                   _ -> Nothing
                          else Nothing

          connects :: Dir -> ThreeState
          connects R = let tile = index2DArray g (y,x+1)
                       in if tile `elem` [Just (Trace Horz), Just (Trace AboveLeft), Just (Trace BelowLeft)]
                          then On
                          else if tile == Just Empty
                               then HiZ
                               else Off
          connects U = let tile = index2DArray g (y-1,x)
                       in if tile `elem` [Just (Trace Vert), Just (Trace BelowRight), Just (Trace BelowLeft)]
                          then On
                          else if tile == Just Empty
                               then HiZ
                               else Off
          connects L = let tile = index2DArray g (y,x-1)
                       in if tile `elem` [Just (Trace Horz), Just (Trace AboveRight), Just (Trace BelowRight)]
                          then On
                          else if tile == Just Empty
                               then HiZ
                               else Off
          connects D = let tile = index2DArray g (y+1,x)
                       in if tile `elem` [Just (Trace Vert), Just (Trace AboveRight), Just (Trace AboveLeft)]
                          then On
                          else if tile == Just Empty
                               then HiZ
                               else Off

          twoOnOrTwoOff :: [ThreeState] -> Bool
          twoOnOrTwoOff lst = (length $ filter (/=On) lst) == 2 
                           || (length $ filter (/=Off) lst) == 2

          tupToList :: (a,a,a,a) -> [a]
          tupToList (a,b,c,d) = [a,b,c,d]


index2DArray :: Array (Int,Int) e -> (Int,Int) -> Maybe e
index2DArray arr idx@(y,x)
    | y >= lowY && y <= hiY
      && x >= lowX && x <= hiX = Just (arr ! idx)
    | otherwise                = Nothing
    where ((lowY,lowX), (hiY,hiX)) = bounds arr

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


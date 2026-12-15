module StipendThunk where

-- Definición de una beca con su monto en Double
data Scholarship = Scholarship
  { scholarshipName :: String
  , amount          :: Double
  } deriving (Show, Eq)

-- Detecta si existe conflicto entre dos becas usando evaluación perezosa con any
hasConflict :: Scholarship -> Scholarship -> [(Scholarship, Scholarship)] -> Bool
hasConflict a b conflicts = any (`elem` [(a, b), (b, a)]) conflicts

-- Valida que una combinación de becas no tenga conflictos internos
isValidSubset :: [Scholarship] -> [(Scholarship, Scholarship)] -> Bool
isValidSubset [] _ = True
isValidSubset (x:xs) conflicts = not hasConflictWithHead && isValidSubset xs conflicts
  where
    hasConflictWithHead = any conflictsWithX xs
    conflictsWithX y    = hasConflict x y conflicts

-- Suma recursivamente el monto total de una lista de becas
subsetWeight :: [Scholarship] -> Double
subsetWeight []     = 0.0
subsetWeight (x:xs) = amount x + subsetWeight xs

-- Genera todos los subconjuntos candidatos (conjunto potencia)
subsets :: [a] -> [[a]]
subsets []     = [[]]
subsets (x:xs) = withoutX ++ withX
  where
    withoutX = subsets xs
    withX    = map (x :) withoutX

{- Versión alternativa con foldr:
subsetWeightFoldr :: [Scholarship] -> Double
subsetWeightFoldr xs = foldr (\x acc -> amount x + acc) 0.0 xs

subsetsFoldr :: [a] -> [[a]]
subsetsFoldr xs = foldr (\x acc -> acc ++ map (x :) acc) [[]] xs
-}

-- Selecciona el subconjunto válido con el mayor monto acumulado
bestSubset :: [[Scholarship]] -> [Scholarship]
bestSubset [s] = s
bestSubset (s:ss)
  | subsetWeight s > subsetWeight bestOfRest = s
  | otherwise = bestOfRest
  where
    bestOfRest = bestSubset ss

-- Flujo la generación, el filtrado y la selección de la mejor combinación
bestCombination :: [Scholarship] -> [(Scholarship, Scholarship)] -> [Scholarship]
bestCombination scholarships conflicts = bestSubset validSubsets
  where
    allSubsets   = subsets scholarships
    validSubsets = filter (\s -> isValidSubset s conflicts) allSubsets
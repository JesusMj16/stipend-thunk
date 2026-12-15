module StipendThunk where

import Data.List (find)

-- Una beca es solo su nombre y cuánto dinero da
data Scholarship = Scholarship
  { scholarshipName :: String
  , amount          :: Double
  } deriving (Show, Eq)

-- Revisa si dos becas chocan entre sí, sin importar el orden en que se escriban.
-- any deja de buscar en cuanto encuentra el primer choque
hasConflict :: Scholarship -> Scholarship -> [(Scholarship, Scholarship)] -> Bool
hasConflict a b conflicts = any (`elem` [(a, b), (b, a)]) conflicts

-- Una combinación sirve solo si ninguna de sus becas choca con otra
isValidSubset :: [Scholarship] -> [(Scholarship, Scholarship)] -> Bool
isValidSubset [] _ = True
isValidSubset (x:xs) conflicts = not hasConflictWithHead && isValidSubset xs conflicts
  where
    hasConflictWithHead = any conflictsWithX xs
    conflictsWithX y    = hasConflict x y conflicts

-- Suma, una por una, lo que da cada beca de la lista
subsetWeight :: [Scholarship] -> Double
subsetWeight []     = 0.0
subsetWeight (x:xs) = amount x + subsetWeight xs

-- Arma todas las combinaciones posibles: por cada beca hay dos caminos, tomarla o dejarla
subsets :: [a] -> [[a]]
subsets []     = [[]]
subsets (x:xs) = withoutX ++ withX
  where
    withoutX = subsets xs
    withX    = map (x :) withoutX

{- La misma idea escrita con foldr, por si se prefiere ese estilo:
subsetWeightFoldr :: [Scholarship] -> Double
subsetWeightFoldr xs = foldr (\x acc -> amount x + acc) 0.0 xs

subsetsFoldr :: [a] -> [[a]]
subsetsFoldr xs = foldr (\x acc -> acc ++ map (x :) acc) [[]] xs
-}

-- De todas las combinaciones válidas, se queda con la que junta más dinero
bestSubset :: [[Scholarship]] -> [Scholarship]
bestSubset [s] = s
bestSubset (s:ss)
  | subsetWeight s > subsetWeight bestOfRest = s
  | otherwise = bestOfRest
  where
    bestOfRest = bestSubset ss

-- Junta todo el proceso: genera las combinaciones, descarta las que chocan y elige la mejor
bestCombination :: [Scholarship] -> [(Scholarship, Scholarship)] -> [Scholarship]
bestCombination scholarships conflicts = bestSubset validSubsets
  where
    allSubsets   = subsets scholarships
    validSubsets = filter (\s -> isValidSubset s conflicts) allSubsets

-- Devuelve la primera combinación válida que alcance la meta, y se detiene ahí
buscarBecasParaMeta :: Double -> [Scholarship] -> [(Scholarship, Scholarship)] -> Maybe [Scholarship]
buscarBecasParaMeta meta becas conflictos = find cumple (subsets becas)
  where
    cumple s = isValidSubset s conflictos && subsetWeight s >= meta

-- Una tabla sin fin: prueba metas de 1000 en 1000 y solo calcula las que se piden
tablaBecas :: [Scholarship] -> [(Scholarship, Scholarship)] -> [(Double, Maybe [Scholarship])]
tablaBecas becas conflictos =
  [ (meta, buscarBecasParaMeta meta becas conflictos) | meta <- [1000, 2000 ..] ]

-- Recorre la tabla y se detiene en la primera meta que ya no se puede cubrir
metasAlcanzables :: [Scholarship] -> [(Scholarship, Scholarship)] -> [(Double, Maybe [Scholarship])]
metasAlcanzables becas conflictos = takeWhile esPosible (tablaBecas becas conflictos)
  where
    esPosible (_, Just _)  = True
    esPosible (_, Nothing) = False
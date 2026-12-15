module Main where

import StipendThunk
import Datasets
import Data.Maybe (isNothing)

-- Imprime el nombre de la prueba y si pasó o falló
assertTest :: String -> Bool -> IO ()
assertTest nombre paso =
  putStrLn $ (if paso then "[PASS] " else "[FAIL] ") ++ nombre

main :: IO ()
main = do
  putStrLn "=== LABORATORIO DE PRUEBAS: STIPEND-THUNK ==="

  -- 1. Primero las piezas sueltas: conflictos, validación y generación de combinaciones
  assertTest "Detecta conflicto directo: jef con gertrudis"
    (hasConflict jef gertrudis conflicts4)

  assertTest "Detecta conflicto en orden inverso: gertrudis con jef"
    (hasConflict gertrudis jef conflicts4)

  assertTest "Valida combinacion compatible"
    (isValidSubset [jef, bbva, utmFood] conflicts4)

  assertTest "Rechaza combinacion con conflicto"
    (not (isValidSubset [jef, gertrudis] conflicts4))

  assertTest "Genera 2^4 = 16 subconjuntos para sample4"
    (length (subsets sample4) == 16)

  -- 2. Todo el proceso junto con el caso chico de 4 becas
  let res4 = bestCombination sample4 conflicts4
  assertTest "Caso n=4: combinacion valida y monto maximo de $9,100"
    (isValidSubset res4 conflicts4 && subsetWeight res4 == 9100.0)

  -- 3. Todo el proceso junto con las 10 becas reales
  let res10 = bestCombination scholarships10 conflicts10
  assertTest "Caso n=10: combinacion valida y monto maximo de $13,450"
    (isValidSubset res10 conflicts10 && subsetWeight res10 == 13450.0)

  -- 4. Comprueba que pedir solo 2 combinaciones no obliga a calcular todas
  let primerasDos = take 2 (filter (\s -> isValidSubset s conflicts10) (subsets scholarships10))
  assertTest "Evaluacion perezosa: toma 2 validas sin evaluar las 1024"
    (length primerasDos == 2 && all (\s -> isValidSubset s conflicts10) primerasDos)

  -- 5. Etapa 2: buscar una meta con find, la tabla infinita y el corte con takeWhile
  assertTest "buscarBecasParaMeta, meta $5,000 con n=4: encuentra combinacion valida" $
    case buscarBecasParaMeta 5000 sample4 conflicts4 of
      Just comb -> isValidSubset comb conflicts4 && subsetWeight comb >= 5000.0
      Nothing   -> False

  assertTest "buscarBecasParaMeta, meta $999,999 con n=4: devuelve Nothing si la meta es imposible"
    (isNothing (buscarBecasParaMeta 999999 sample4 conflicts4))

  let metas4 = metasAlcanzables sample4 conflicts4
  assertTest "metasAlcanzables con n=4: detiene la tabla infinita en $9,000, 9 metas"
    (length metas4 == 9 && fst (last metas4) == 9000.0)

  assertTest "buscarBecasParaMeta, meta $2,000 con n=22: corta antes de evaluar 2^22" $
    case buscarBecasParaMeta 2000 scholarships22 conflicts22 of
      Just comb -> isValidSubset comb conflicts22 && subsetWeight comb >= 2000.0
      Nothing   -> False

  putStrLn "\nMejor combinacion n=10 encontrada:"
  mapM_ (\b -> putStrLn $ " - " ++ scholarshipName b ++ ": $" ++ show (amount b)) res10
  putStrLn $ "Total: $" ++ show (subsetWeight res10)
module Main where

import StipendThunk
import Datasets

-- Auxiliar en IO para reportar si cada prueba pasa o falla
assertTest :: String -> Bool -> IO ()
assertTest nombre paso =
  putStrLn $ (if paso then "[PASS] " else "[FAIL] ") ++ nombre

main :: IO ()
main = do
  putStrLn "=== LABORATORIO DE PRUEBAS: STIPEND-THUNK ==="

  -- 1. Pruebas unitarias de reglas y generacion
  assertTest "Detecta conflicto directo (jef vs gertrudis)"
    (hasConflict jef gertrudis conflicts4)

  assertTest "Detecta conflicto simetrico (gertrudis vs jef)"
    (hasConflict gertrudis jef conflicts4)

  assertTest "Valida combinacion compatible"
    (isValidSubset [jef, bbva, utmFood] conflicts4)

  assertTest "Rechaza combinacion con conflicto"
    (not (isValidSubset [jef, gertrudis] conflicts4))

  assertTest "Genera 2^4 = 16 subconjuntos para sample4"
    (length (subsets sample4) == 16)

  -- 2. Prueba de integracion: Caso mini (n = 4)
  let res4 = bestCombination sample4 conflicts4
  assertTest "Caso n=4: combinacion valida y monto maximo ($9,100)"
    (isValidSubset res4 conflicts4 && subsetWeight res4 == 9100.0)

  -- 3. Prueba de integracion: Caso real (n = 10)
  let res10 = bestCombination scholarships10 conflicts10
  assertTest "Caso n=10: combinacion valida y monto maximo ($13,450)"
    (isValidSubset res10 conflicts10 && subsetWeight res10 == 13450.0)

  -- 4. Prueba de evaluacion perezosa (corte temprano)
  let primerasDos = take 2 (filter (\s -> isValidSubset s conflicts10) (subsets scholarships10))
  assertTest "Evaluacion perezosa: toma 2 validas sin evaluar las 1024"
    (length primerasDos == 2 && all (\s -> isValidSubset s conflicts10) primerasDos)

  putStrLn "\nMejor combinacion n=10 encontrada:"
  mapM_ (\b -> putStrLn $ " - " ++ scholarshipName b ++ " ($" ++ show (amount b) ++ ")") res10
  putStrLn $ "Total: $" ++ show (subsetWeight res10)
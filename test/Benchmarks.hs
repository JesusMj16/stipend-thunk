module Benchmarks where

import StipendThunk
import Datasets
import System.CPUTime (getCPUTime)
import Text.Printf (printf)
import Control.Exception (evaluate)
import Data.Maybe (isJust)

-- Ejecuta una acción y devuelve su resultado junto con los milisegundos de CPU que tardó
measureMs :: IO a -> IO (a, Double)
measureMs action = do
  start <- getCPUTime
  res   <- action
  end   <- getCPUTime
  let ms = fromIntegral (end - start) / 1e9
  return (res, ms)

-- Compara cuánto cuesta revisar todas las combinaciones contra detenerse en cuanto hay respuesta
runBenchmarks :: IO ()
runBenchmarks = do
  putStrLn "============================================================================"
  putStrLn " BENCHMARK DE RENDIMIENTO: EVALUACION COMPLETA VS. PEREZOSA"
  putStrLn "============================================================================"
  printf "%-36s | %-14s | %-11s | %-10s\n"
    "Escenario" "Subconjuntos" "Tiempo ms" "Resultado"
  putStrLn "----------------------------------------------------------------------------"

  -- 1. El caso más chico, con 4 becas y apenas 16 combinaciones
  (peso4, t4) <- measureMs $ evaluate (subsetWeight (bestCombination sample4 conflicts4))
  printf "%-36s | %-14d | %-11.3f | $%-9.2f\n"
    "Completa: sample4, n=4" (16 :: Int) t4 peso4

  -- 2. El caso real, con las 10 becas a las que se puede aplicar
  (peso10, t10) <- measureMs $ evaluate (subsetWeight (bestCombination scholarships10 conflicts10))
  printf "%-36s | %-14d | %-11.3f | $%-9.2f\n"
    "Completa: scholarships10, n=10" (1024 :: Int) t10 peso10

  -- 3. Con 14 becas, revisando todas las combinaciones sin atajos
  (peso14, t14) <- measureMs $ evaluate (subsetWeight (bestCombination scholarships14 conflicts10))
  printf "%-36s | %-14d | %-11.3f | $%-9.2f\n"
    "Completa: scholarships14, n=14" (16384 :: Int) t14 peso14

  -- 4. Las mismas 14 becas, pero solo se piden las primeras 5 combinaciones válidas
  (cantLazy, tLazy) <- measureMs $ evaluate
    (length (take 5 (filter (\s -> isValidSubset s conflicts10) (subsets scholarships14))))
  printf "%-36s | %-14s | %-11.3f | %d validas\n"
    "Perezosa: take 5 de n=14" "5 de 16,384" tLazy cantLazy

  -- 5. Con 22 becas y una meta de $2,000, find se detiene en la primera que la cumple
  (encontro22, tLazy22) <- measureMs $ evaluate
    (isJust (buscarBecasParaMeta 2000 scholarships22 conflicts22))
  printf "%-36s | %-14s | %-11.3f | %s\n"
    "Perezosa: meta $2,000 en n=22" "<10 de 4.19M" tLazy22 (if encontro22 then "Just" else "Nothing")

  putStrLn "============================================================================"
module Benchmarks where

import StipendThunk
import Datasets
import System.CPUTime (getCPUTime)
import Text.Printf (printf)
import Control.Exception (evaluate)

-- Dataset extendido con n = 14 -> 2^14 = 16,384 subconjuntos
scholarships14 :: [Scholarship]
scholarships14 = scholarships10 ++
  [ Scholarship "Beca Conectividad"        500
  , Scholarship "Apoyo Material Didactico" 650
  , Scholarship "Beca Cultural UTM"        800
  , Scholarship "Beca Deportiva UTM"       850
  ]

-- Mide el tiempo de CPU en milisegundos 
measureMs :: IO a -> IO (a, Double)
measureMs action = do
  start <- getCPUTime
  res   <- action
  end   <- getCPUTime
  let ms = fromIntegral (end - start) / 1e9 -- picosegundos a milisegundos
  return (res, ms)

runBenchmarks :: IO ()
runBenchmarks = do
  putStrLn "=========================================================================="
  putStrLn " BENCHMARK DE RENDIMIENTO: EVALUACION COMPLETA VS. PEREZOSA"
  putStrLn "=========================================================================="
  printf "%-34s | %-12s | %-12s | %-10s\n"
    "Escenario" "Subconjuntos" "Tiempo (ms)" "Resultado"
  putStrLn "--------------------------------------------------------------------------"

  -- 1. Caso mini con n = 4
  (peso4, t4) <- measureMs $ evaluate (subsetWeight (bestCombination sample4 conflicts4))
  printf "%-34s | %-12d | %-12.3f | $%-9.2f\n"
    "Completa: sample4 con n=4" (16 :: Int) t4 peso4

  -- 2. Caso real  n = 10
  (peso10, t10) <- measureMs $ evaluate (subsetWeight (bestCombination scholarships10 conflicts10))
  printf "%-34s | %-12d | %-12.3f | $%-9.2f\n"
    "Completa: scholarships10 con n=10" (1024 :: Int) t10 peso10

  -- 3. Caso escalado n = 14 - Fuerza bruta completa
  (peso14, t14) <- measureMs $ evaluate (subsetWeight (bestCombination scholarships14 conflicts10))
  printf "%-34s | %-12d | %-12.3f | $%-9.2f\n"
    "Completa: scholarships14 con n=14" (16384 :: Int) t14 peso14

  -- 4. Caso escalado n = 14 - Corte temprano con evaluacion perezosa tomamos los 5 primeros subsets
  (cantLazy, tLazy) <- measureMs $ evaluate
    (length (take 5 (filter (\s -> isValidSubset s conflicts10) (subsets scholarships14))))
  printf "%-34s | %-12s | %-12.3f | %d validas\n"
    "Perezosa: take 5 de n=14" "5 de 16,384" tLazy cantLazy

  putStrLn "=========================================================================="
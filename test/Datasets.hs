module Datasets where

import StipendThunk

-- Las 10 becas reales que se usan en casi todas las pruebas
jef       = Scholarship "Jovenes Escribiendo el Futuro" 2900
bbva      = Scholarship "BBVA Chavos que Inspiran"      4800
telmex    = Scholarship "Fundacion Telmex Telcel"       1500
santander = Scholarship "Santander Manutencion"          900
gertrudis = Scholarship "Gertrudis Bocanegra"            950
transport = Scholarship "Transporte Universitario"       750
oaxaca    = Scholarship "Manutencion Oaxaca SUBES"      1000
social    = Scholarship "Elisa Acuna Servicio Social"   1000
excel     = Scholarship "Elisa Acuna Excelencia"        1200
utmFood   = Scholarship "Beca Alimentaria UTM"          1400

-- Becas extra para hacer crecer el problema a 14, 15, 20 y 22 becas
conectividad  = Scholarship "Beca Conectividad"         500
material      = Scholarship "Apoyo Material Didactico"  650
cultural      = Scholarship "Beca Cultural UTM"         800
deportiva     = Scholarship "Beca Deportiva UTM"        850
idiomas       = Scholarship "Beca Idiomas UTM"         1100
movilidad     = Scholarship "Movilidad Nacional"       1800
investigacion = Scholarship "Verano de Investigacion"  1600
titulacion    = Scholarship "Apoyo Titulacion"         1300
tutoria       = Scholarship "Beca Tutorias Pares"       900
laboratorio   = Scholarship "Auxiliar de Laboratorio"  1200
editorial     = Scholarship "Apoyo Editorial UTM"      1050
emprende      = Scholarship "Impulso Emprendedor"      1250

-- Caso chico: 4 becas dan 16 combinaciones
sample4 :: [Scholarship]
sample4 = [jef, bbva, gertrudis, utmFood]

conflicts4 :: [(Scholarship, Scholarship)]
conflicts4 =
  [ (jef, gertrudis)
  ]

-- Caso real: 10 becas dan 1,024 combinaciones
scholarships10 :: [Scholarship]
scholarships10 =
  [ jef, bbva, telmex, santander, gertrudis
  , transport, oaxaca, social, excel, utmFood
  ]

conflicts10 :: [(Scholarship, Scholarship)]
conflicts10 =
  [ (jef, gertrudis)
  , (jef, oaxaca)
  , (gertrudis, oaxaca)
  , (social, excel)
  ]

-- Un paso más: 14 becas dan 16,384 combinaciones
scholarships14 :: [Scholarship]
scholarships14 = scholarships10 ++
  [ conectividad, material, cultural, deportiva ]

-- Casos grandes de la fase 3: 15, 20 y 22 becas, donde ya se nota el crecimiento exponencial
scholarships15 :: [Scholarship]
scholarships15 = scholarships14 ++ [ idiomas ]

scholarships20 :: [Scholarship]
scholarships20 = scholarships15 ++
  [ movilidad, investigacion, titulacion, tutoria, laboratorio ]

scholarships22 :: [Scholarship]
scholarships22 = scholarships20 ++
  [ editorial, emprende ]

conflicts22 :: [(Scholarship, Scholarship)]
conflicts22 = conflicts10 ++
  [ (cultural, deportiva)
  , (movilidad, laboratorio)
  ]
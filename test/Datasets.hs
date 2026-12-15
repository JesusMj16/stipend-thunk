module Datasets where

import StipendThunk

-- Variables de becas individuales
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

-- Caso mini (n = 4)
sample4 :: [Scholarship]
sample4 = [jef, bbva, gertrudis, utmFood]

-- Legalmente no se pueden cobrar dos becas federales
conflicts4 :: [(Scholarship, Scholarship)]
conflicts4 =
  [ (jef, gertrudis)
  ]

-- Caso real (n = 10)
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
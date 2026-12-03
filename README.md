# Satisfacción de compradores de autos nuevos con árbol de decisión y Random Forest en R

Evaluación del Primer Parcial de **Modelamiento** (paralelo A, tercer semestre) — Ingeniería en Ciencia de Datos e Inteligencia Artificial, Universidad Nacional de Chimborazo.

## Qué se solicitó

Como científico de datos de una consultora, analizar en R una encuesta de personas que compraron un vehículo en una agencia de autos nuevos para responder dos preguntas de investigación:

1. ¿Cuáles son los principales aspectos o características que una persona evalúa al momento de adquirir un auto nuevo?
2. ¿Es posible generar un modelo "confiable" que permita predecir el impacto que tendrá un nuevo modelo de auto recién insertado en el mercado?

Las respuestas debían respaldarse con métodos vistos en clase y escribirse como comentarios al final del script.

## Datos

`car.data.csv` (1728 registros, sin encabezados). Todas las variables son ordinales, de menor a mayor valor:

| Variable | Niveles |
|---|---|
| precio_pagado | low, med, high, vhigh |
| costo_mantenimiento | low, med, high, vhigh |
| numero_puertas | 2, 3, 4, 5more |
| numero_pasajeros | 2, 4, more |
| tamano_maletero | small, med, big |
| nivel_seguridad | low, med, high |
| **nivel_satisfaccion** (clase a predecir) | unacc, acc, good, vgood |

## Cómo se resolvió

El script [`Examen_Parcial_Modelamiento.R`](Examen_Parcial_Modelamiento.R) sigue este orden:

1. **Importación y revisión**: nombres de columnas, datos faltantes y duplicados.
2. **Variables ordinales**: conversión a factores ordenados y resumen de la base.
3. **Pregunta 1**: tablas de frecuencia de cada característica frente a la satisfacción, gráficos de mosaico y prueba chi-cuadrado.
4. **Pregunta 2**: división 80 % entrenamiento / 20 % validación, árbol de decisión y Random Forest evaluados con la matriz de confusión, importancia de variables y predicción de un auto nuevo.
5. **Conclusiones**: respuesta y justificación de cada pregunta, como comentarios al final del script.

## Resultados principales

- La **seguridad** y la **capacidad de pasajeros** son condiciones mínimas de compra; después pesan el precio y el costo de mantenimiento. El número de puertas no influye.
- El **Random Forest** es el modelo más confiable: superó al árbol de decisión en exactitud y Kappa al validarlo con autos que no participaron en el entrenamiento.

## Cómo ejecutarlo

```r
install.packages(c("dplyr", "ggplot2", "ggmosaic2", "rpart", "rpart.plot", "caret", "randomForest"))
```

Abrir el proyecto en RStudio con `car.data.csv` en la misma carpeta que el script y ejecutarlo completo.

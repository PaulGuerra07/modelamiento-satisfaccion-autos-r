library(dplyr)
library(ggplot2)
library(ggmosaic2)
library(rpart)
library(rpart.plot)
library(caret)
library(randomForest)

##Importacion de los datos (el archivo no trae encabezados)##
datos <- read.csv("car.data.csv", header = FALSE)
colnames(datos) <- c("precio_pagado", "costo_mantenimiento", "numero_puertas", "numero_pasajeros",
                     "tamano_maletero", "nivel_seguridad", "nivel_satisfaccion")
glimpse(datos)
colSums(is.na(datos))
sum(duplicated(datos))

##Variables ordinales de menor a mayor valor##
datos$precio_pagado <- factor(datos$precio_pagado, levels = c("low", "med", "high", "vhigh"), ordered = T)
datos$costo_mantenimiento <- factor(datos$costo_mantenimiento, levels = c("low", "med", "high", "vhigh"), ordered = T)
datos$numero_puertas <- factor(datos$numero_puertas, levels = c("2", "3", "4", "5more"), ordered = T)
datos$numero_pasajeros <- factor(datos$numero_pasajeros, levels = c("2", "4", "more"), ordered = T)
datos$tamano_maletero <- factor(datos$tamano_maletero, levels = c("small", "med", "big"), ordered = T)
datos$nivel_seguridad <- factor(datos$nivel_seguridad, levels = c("low", "med", "high"), ordered = T)
datos$nivel_satisfaccion <- factor(datos$nivel_satisfaccion, levels = c("unacc", "acc", "good", "vgood"), ordered = T)
summary(datos)

##Clase a predecir##
table(datos$nivel_satisfaccion)
ggplot(datos, aes(x = nivel_satisfaccion, fill = nivel_satisfaccion)) + geom_bar()

##Pregunta 1: caracteristicas que evalua el comprador##
# Tablas cruzadas con la satisfaccion
table(datos$nivel_seguridad, datos$nivel_satisfaccion)
table(datos$numero_pasajeros, datos$nivel_satisfaccion)
table(datos$costo_mantenimiento, datos$nivel_satisfaccion)
table(datos$numero_puertas, datos$nivel_satisfaccion)

ggplot(datos) + geom_mosaic(aes(x = product(nivel_satisfaccion, nivel_seguridad), fill = nivel_satisfaccion))
ggplot(datos) + geom_mosaic(aes(x = product(nivel_satisfaccion, numero_pasajeros), fill = nivel_satisfaccion))

# Prueba chi-cuadrado (asociacion de cada caracteristica con la satisfaccion)
chisq.test(datos$nivel_satisfaccion, datos$precio_pagado)
chisq.test(datos$nivel_satisfaccion, datos$costo_mantenimiento)
chisq.test(datos$nivel_satisfaccion, datos$numero_puertas)
chisq.test(datos$nivel_satisfaccion, datos$numero_pasajeros)
chisq.test(datos$nivel_satisfaccion, datos$tamano_maletero)
chisq.test(datos$nivel_satisfaccion, datos$nivel_seguridad)

##Pregunta 2: modelo de prediccion (80 % entrenamiento - 20 % validacion)##
set.seed(1507)
indice <- sample(1:nrow(datos), round(0.8 * nrow(datos)), replace = F)
df_entrena <- datos[indice, ]
df_valida <- datos[-indice, ]

# Modelo 1: arbol de decision
arbol <- rpart(nivel_satisfaccion ~ ., data = df_entrena)
rpart.plot(arbol, extra = 0, fallen.leaves = FALSE, tweak = 1.3, legend.x = NA)
arbol$variable.importance
predic_arbol <- predict(arbol, df_valida, type = "class")
confusionMatrix(data = predic_arbol, reference = df_valida$nivel_satisfaccion)

# Modelo 2: Random Forest
bosque <- randomForest(nivel_satisfaccion ~ ., data = df_entrena)
predic_bosque <- predict(bosque, df_valida, type = "class")
confusionMatrix(data = predic_bosque, reference = df_valida$nivel_satisfaccion)
varImpPlot(bosque)

##Prediccion de un auto nuevo que ingresa al mercado##
auto_nuevo <- datos[1, 1:6]
auto_nuevo[1, ] <- list("low", "med", "4", "4", "big", "high")
predict(bosque, auto_nuevo, type = "prob")

##CONCLUSIONES##

# 1. Cuales son los principales aspectos o caracteristicas que una persona evalua
#    al momento de adquirir un auto nuevo? (justifique)
# La persona evalua en primer lugar la seguridad del auto y la cantidad
# de pasajeros que puede llevar, y en segundo lugar lo que va a gastar, tanto en la
# compra como en el mantenimiento; el maletero tiene un peso menor y el numero de
# puertas no influye en su decision.
# En las tablas cruzadas y en los graficos de mosaico se observa que
# ningun auto con seguridad baja o con capacidad para solo dos personas fue
# aceptado, por lo que ambas caracteristicas actuan como condiciones minimas de
# compra, y los autos con mantenimiento alto o muy alto nunca llegan a una buena
# calificacion. La prueba chi-cuadrado confirma que todas las caracteristicas se
# relacionan con la satisfaccion excepto el numero de puertas, y tanto el arbol de
# decision como el Random Forest colocan a la seguridad y a los pasajeros como las
# variables mas importantes, seguidas por los costos.

# 2. Es posible generar un modelo "confiable" para este cliente a partir de los
#    datos, que permita predecir el impacto que tendra un nuevo modelo de auto
#    recien insertado en el mercado? (justifique)
# Si es posible, y el modelo mas confiable es el Random Forest.
# Al probarlo con autos que no participaron en su entrenamiento, el
# Random Forest acerto en casi todos los casos y supero al arbol de decision, como
# muestran su exactitud y su indice Kappa en la matriz de confusion. Por ello, la
# empresa puede ingresar las caracteristicas de un auto antes de lanzarlo y
# anticipar como lo calificaran los compradores; por ejemplo, un auto de precio
# bajo, mantenimiento medio, cuatro puertas, cuatro pasajeros, maletero grande y
# seguridad alta fue clasificado como muy satisfactorio. Su limite es que se
# equivoca un poco mas al separar los autos "good" de los "vgood", porque en la
# encuesta hay pocos casos de esas calificaciones.

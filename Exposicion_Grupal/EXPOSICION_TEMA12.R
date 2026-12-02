# TEMA 12 - EXPOSICIÓN (R): Cusco -> Urcos, Sicuani y Espinar
install.packages("jsonlite")

# Coordenadas (latitud, longitud) aproximadas de la plaza de cada ciudad
lugares <- data.frame(
  nombre = c("Cusco", "Urcos", "Sicuani", "Espinar (Yauri)"),
  lat    = c(-13.5167, -13.6878, -14.2711, -14.7936),
  lon    = c(-71.9786, -71.6253, -71.2261, -71.4139),
  stringsAsFactors = FALSE
)

# Ver la tabla completa
print(lugares)

# Mostrar las coordenadas de cada lugar
for (i in 1:nrow(lugares)) {
  cat(sprintf("%s: lat=%.4f, lon=%.4f\n",
              lugares$nombre[i], lugares$lat[i], lugares$lon[i]))
}



##################graficar los lugares con plot()

# Abrir el archivo de imagen donde se guardará el mapa
png("mapa_basico_R.png", width = 3000, height = 2100, res = 300)

# Graficar los puntos (x = longitud, y = latitud)
plot(
  lugares$lon, lugares$lat,
  pch  = 19,
  col  = "red",
  cex  = 1.5,
  xlab = "Longitud",
  ylab = "Latitud",
  main = "Ubicación de Cusco, Urcos, Sicuani y Espinar",
  asp  = 1,                                   # escala igual en ambos ejes
  xlim = range(lugares$lon) + c(-0.3, 0.5)    # margen para que quepan las etiquetas
)

# Agregar una etiqueta de texto a cada punto
text(
  lugares$lon, lugares$lat,
  labels = lugares$nombre,
  pos    = 4,        # etiqueta a la derecha del punto
  cex    = 0.9
)

# Cuadrícula
grid()

# Cerrar el archivo (esto guarda la imagen)
dev.off()

# Volver a dibujar el mismo gráfico en el panel Plots de RStudio
plot(
  lugares$lon, lugares$lat,
  pch = 19, col = "red", cex = 1.5,
  xlab = "Longitud", ylab = "Latitud",
  main = "Ubicación de Cusco, Urcos, Sicuani y Espinar",
  asp = 1,
  xlim = range(lugares$lon) + c(-0.3, 0.5)
)
text(lugares$lon, lugares$lat, labels = lugares$nombre, pos = 4, cex = 0.9)
grid()





# TAREA 2 (parte 1, R): función de distancia con Haversine

distancia_haversine <- function(lat1, lon1, lat2, lon2) {
  
  # Radio medio de la Tierra en kilómetros
  R <- 6371
  
  # Convertir grados a radianes
  lat1 <- lat1 * pi / 180
  lon1 <- lon1 * pi / 180
  lat2 <- lat2 * pi / 180
  lon2 <- lon2 * pi / 180
  
  # Diferencias de coordenadas
  dlat <- lat2 - lat1
  dlon <- lon2 - lon1
  
  # Fórmula de Haversine
  a <- sin(dlat / 2)^2 +
    cos(lat1) * cos(lat2) * sin(dlon / 2)^2
  
  c <- 2 * asin(sqrt(a))
  
  # Distancia en kilómetros
  distancia <- R * c
  
  return(distancia)
}


# Probar la función con dos lugares: Cusco (fila 1) y Urcos (fila 2)
distancia <- distancia_haversine(
  lugares$lat[1], lugares$lon[1],
  lugares$lat[2], lugares$lon[2]
)

cat("Distancia entre Cusco y Urcos:\n")
cat(sprintf("%.3f km\n", distancia))







# TAREA 2 (parte 2, R): distancias desde el primer lugar (Cusco)

# Obtener el primer lugar de la tabla
primer_nombre <- lugares$nombre[1]
lat1 <- lugares$lat[1]
lon1 <- lugares$lon[1]

cat("DISTANCIAS DESDE:", primer_nombre, "\n")
cat("-----------------------------------\n")

# Recorrer todos los lugares excepto el primero (filas 2 a 4)
for (i in 2:nrow(lugares)) {
  
  distancia <- distancia_haversine(
    lat1, lon1,
    lugares$lat[i], lugares$lon[i]
  )
  
  cat(sprintf("Hasta %s: %.3f km\n", lugares$nombre[i], distancia))
}








# TAREA 2 (parte 3, R): par más cercano y más lejano

# Todas las combinaciones de 2 filas (cada columna de la matriz es un par)
pares <- combn(nrow(lugares), 2)
n <- ncol(pares)

# Vectores para guardar los resultados
lugar1    <- character(n)
lugar2    <- character(n)
distancia <- numeric(n)

# Calcular la distancia de cada par
for (k in 1:n) {
  i <- pares[1, k]
  j <- pares[2, k]
  
  lugar1[k]    <- lugares$nombre[i]
  lugar2[k]    <- lugares$nombre[j]
  distancia[k] <- distancia_haversine(
    lugares$lat[i], lugares$lon[i],
    lugares$lat[j], lugares$lon[j]
  )
}

resultados <- data.frame(lugar1, lugar2, distancia, stringsAsFactors = FALSE)

# Identificar el par más cercano y el más lejano
mas_cercano <- resultados[which.min(resultados$distancia), ]
mas_lejano  <- resultados[which.max(resultados$distancia), ]

# Mostrar todas las distancias
cat("TODAS LAS DISTANCIAS\n")
for (k in 1:nrow(resultados)) {
  cat(sprintf("%s - %s: %.3f km\n",
              resultados$lugar1[k], resultados$lugar2[k], resultados$distancia[k]))
}

cat("\nPAR MÁS CERCANO\n")
cat(mas_cercano$lugar1, "-", mas_cercano$lugar2, "\n")
cat(sprintf("Distancia: %.3f km\n", mas_cercano$distancia))

cat("\nPAR MÁS LEJANO\n")
cat(mas_lejano$lugar1, "-", mas_lejano$lugar2, "\n")
cat(sprintf("Distancia: %.3f km\n", mas_lejano$distancia))






# TAREA 3 (parte 1, R): crear y guardar el archivo GeoJSON
library(jsonlite)

# Lista donde guardaremos una Feature por cada lugar
features <- list()

# Recorrer los lugares
for (i in 1:nrow(lugares)) {
  
  feature <- list(
    type = "Feature",
    properties = list(
      nombre = lugares$nombre[i]
    ),
    geometry = list(
      type = "Point",
      coordinates = c(lugares$lon[i], lugares$lat[i])   # ¡OJO! primero longitud, luego latitud
    )
  )
  
  features[[i]] <- feature
}

# Crear el GeoJSON completo
geojson_mio <- list(
  type = "FeatureCollection",
  features = features
)

# Convertir a texto JSON
texto_json <- toJSON(geojson_mio, auto_unbox = TRUE, pretty = TRUE, digits = NA)

# Guardar el archivo
write(texto_json, file = "mis_lugares_R.geojson")

cat("Archivo mis_lugares_R.geojson guardado correctamente.\n")









# TAREA 3 (parte 2, R): reabrir el archivo y verificarlo
library(jsonlite)

# Reabrir el archivo (simplifyVector = FALSE mantiene la estructura de listas)
datos <- fromJSON("mis_lugares_R.geojson", simplifyVector = FALSE)

# Verificar cantidad de features
cat("Número de lugares:", length(datos$features), "\n")

# Verificar el primer lugar
primer_lugar <- datos$features[[1]]

cat("Primer lugar:\n")
cat(primer_lugar$properties$nombre, "\n")

cat("Coordenadas:\n")
coords <- unlist(primer_lugar$geometry$coordinates)
print(coords)

# Verificar la estructura con stopifnot
stopifnot(datos$type == "FeatureCollection")

stopifnot(length(datos$features) == 4)

stopifnot(isTRUE(all.equal(coords, c(lugares$lon[1], lugares$lat[1]))))

cat("\nVerificación correcta del archivo GeoJSON.\n")


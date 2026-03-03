# ============================================================================
# ANALYSE STATISTIQUE MULTIVARIÉE
# Données socio-économiques mondiales
# ============================================================================

# Chargement des bibliothèques nécessaires
library(dplyr)
library(tidyr)
library(magrittr)
library(FactoMineR)
library(factoextra)
library(cluster)
library(vtable)
library(mclust)

# Définir le répertoire de travail
setwd("./Projet_S3/") 

cat("============================================================================\n")
cat("CHARGEMENT ET PRÉPARATION DES DONNÉES\n")
cat("============================================================================\n\n")

# Import des données 
tryCatch({
  child_work <- read.csv("average-working-hours-of-children.csv", stringsAsFactors = FALSE)
  gdp <- read.csv("gdp-per-capita-maddison-project-database.csv", stringsAsFactors = FALSE)
  hdi <- read.csv("human-development-index.csv", stringsAsFactors = FALSE)
  military <- read.csv("military-spending-as-a-share-of-gdp-sipri.csv", stringsAsFactors = FALSE)
  corruption <- read.csv("political-corruption-index.csv", stringsAsFactors = FALSE)
  homicide <- read.csv("homicide-rate-unodc.csv", stringsAsFactors = FALSE)
}, error = function(e) {
  cat("Erreur lors du chargement des fichiers. Vérifiez le répertoire de travail.\n")
  stop("Arrêt du script : données manquantes.")
})

# Renommer les colonnes
colnames(child_work)[4] <- "ChildWorkHours"
colnames(gdp)[4] <- "GDPperCapita"
colnames(hdi)[4] <- "HDI"
colnames(military)[4] <- "MilitarySpending"
colnames(corruption)[4] <- "CorruptionIndex"
colnames(homicide)[4] <- "HomicideRate"

# Sélectionner les colonnes utiles
child_work <- child_work %>% select(Entity, Code, Year, ChildWorkHours)
gdp <- gdp %>% select(Entity, Code, Year, GDPperCapita)
hdi <- hdi %>% select(Entity, Code, Year, HDI)
military <- military %>% select(Entity, Code, Year, MilitarySpending)
corruption <- corruption %>% select(Entity, Code, Year, CorruptionIndex)
homicide <- homicide %>% select(Entity, Code, Year, HomicideRate)

# Fusionner les données
data_merged <- child_work %>%
  full_join(gdp, by = c("Entity", "Code", "Year")) %>%
  full_join(hdi, by = c("Entity", "Code", "Year")) %>%
  full_join(military, by = c("Entity", "Code", "Year")) %>%
  full_join(corruption, by = c("Entity", "Code", "Year")) %>%
  full_join(homicide, by = c("Entity", "Code", "Year"))

# Nettoyage et filtrage (Dernière année dispo)
data_complete <- data_merged %>%
  filter(!is.na(ChildWorkHours) & !is.na(GDPperCapita) & 
           !is.na(HDI) & !is.na(MilitarySpending) & 
           !is.na(CorruptionIndex) & !is.na(HomicideRate)) %>%
  group_by(Entity) %>%
  filter(Year == max(Year)) %>%
  ungroup()

# Afficher un aperçu
cat("Nombre d'observations complètes:", nrow(data_complete), "\n")
if(nrow(data_complete) == 0) stop("Pas assez de données complètes.")

# Préparer la base pour l'analyse
data_analysis <- data_complete %>%
  select(Entity, Code, Year, ChildWorkHours, GDPperCapita, HDI, MilitarySpending, CorruptionIndex, HomicideRate)

vars_num <- c("ChildWorkHours", "GDPperCapita", "HDI", "MilitarySpending", "CorruptionIndex", "HomicideRate")

cat("\n============================================================================\n")
cat("1. ANALYSE UNIVARIÉE\n")
cat("============================================================================\n\n")

# Statistiques descriptives
moyennes <- colMeans(data_analysis[, vars_num], na.rm = TRUE)
ecarts_types <- apply(data_analysis[, vars_num], 2, sd, na.rm = TRUE)
cv <- (ecarts_types / moyennes) * 100

stats_desc <- data.frame(
  Variable = vars_num,
  Moyenne = round(moyennes, 3),
  Ecart_Type = round(ecarts_types, 3),
  CV_pourcent = round(cv, 2)
)
print(stats_desc)

cat("\n============================================================================\n")
cat("2. ANALYSE BIVARIÉE\n")
cat("============================================================================\n\n")

# Matrice de corrélation
cor_matrix <- cor(data_analysis[, vars_num], use = "complete.obs")
print(round(cor_matrix, 3))

cat("\n============================================================================\n")
cat("3. ANALYSE EN COMPOSANTES PRINCIPALES (ACP)\n")
cat("============================================================================\n\n")

# Réaliser l'ACP
pca_result <- PCA(data_analysis[, vars_num], scale.unit = TRUE, ncp = 5, graph = FALSE)

# Résultats ACP
eigenvalues <- pca_result$eig
cat("Valeurs propres:\n")
print(round(eigenvalues, 3))
cat("\nContributions des variables:\n")
print(round(pca_result$var$contrib[, 1:2], 2))


cat("\n============================================================================\n")
cat("3b. PROJECTION DE L'ENSEMBLE DES DONNÉES SUR LE REPÈRE\n")
cat("============================================================================\n\n")

# 1. Préparation des données graphiques
coord_indiv <- pca_result$ind$coord[, 1:2]
rownames(coord_indiv) <- data_analysis$Entity

# Pourcentages de variance
var_axe1 <- round(pca_result$eig[1, 2], 1)
var_axe2 <- round(pca_result$eig[2, 2], 1)

# Limites du graphique
xlim_max <- max(abs(coord_indiv[,1])) * 1.1
ylim_max <- max(abs(coord_indiv[,2])) * 1.1

cat("Génération du graphique avec projections pour tous les individus...\n")

# 2. Initialisation du graphique vide
plot(coord_indiv, 
     type = "n", 
     xlim = c(-xlim_max, xlim_max), 
     ylim = c(-ylim_max, ylim_max),
     asp = 1, # Repère orthonormé important pour l'interprétation des distances
     main = "Projection de l'ensemble des pays sur le plan factoriel (Dim 1 & 2)",
     xlab = paste0("Dimension 1 (", var_axe1, "%)"),
     ylab = paste0("Dimension 2 (", var_axe2, "%)"),
     frame.plot = FALSE
)

# 3. Ajout des lignes de projection pour TOUS les points
# Lignes verticales vers l'axe X (gris clair, pointillé fin)
segments(x0 = coord_indiv[,1], y0 = coord_indiv[,2], 
         x1 = coord_indiv[,1], y1 = 0, 
         col = "grey85", lty = 3, lwd = 0.8)

# Lignes horizontales vers l'axe Y (gris clair, pointillé fin)
segments(x0 = coord_indiv[,1], y0 = coord_indiv[,2], 
         x1 = 0, y1 = coord_indiv[,2], 
         col = "grey85", lty = 3, lwd = 0.8)

# 4. Ajout des axes principaux (Noir plus marqué)
abline(h = 0, v = 0, lty = 1, col = "black", lwd = 1)

# 5. Ajout des points
points(coord_indiv, pch = 19, col = "steelblue", cex = 0.8)
cat("Graphique généré.\n")


cat("\n============================================================================\n")
cat("4. CLASSIFICATION K-MEANS\n")
cat("============================================================================\n\n")

# Standardiser les données
data_scaled <- scale(data_analysis[, vars_num])

# Méthode du coude
wss <- numeric(10)
for (k in 1:10) {
  kmeans_temp <- kmeans(data_scaled, centers = k, nstart = 25)
  wss[k] <- kmeans_temp$tot.withinss
}
print(data.frame(k = 1:10, WSS = round(wss, 2)))

# Méthode de la silhouette
sil_width <- numeric(9)
for (k in 2:10) {
  kmeans_temp <- kmeans(data_scaled, centers = k, nstart = 25)
  sil <- silhouette(kmeans_temp$cluster, dist(data_scaled))
  sil_width[k-1] <- mean(sil[, 3])
}
k_optimal <- which.max(sil_width) + 1
cat("\nNombre de classes retenu: k =", k_optimal, "\n\n")

# K-Means Final
set.seed(123)
kmeans_final <- kmeans(data_scaled, centers = k_optimal, nstart = 50)
print(table(kmeans_final$cluster))

# Centres des clusters
centers_df <- as.data.frame(kmeans_final$centers)
rownames(centers_df) <- paste0("Cluster_", 1:k_optimal)
print(round(centers_df, 3))

# Description des clusters
data_analysis$Cluster_KMeans <- kmeans_final$cluster
for (i in 1:k_optimal) {
  cluster_data <- data_analysis %>% filter(Cluster_KMeans == i)
  cat("\nCluster", i, "(n =", nrow(cluster_data), "):\n")
  print(round(colMeans(cluster_data[, vars_num]), 2))
  cat("Exemples:", paste(head(cluster_data$Entity, 5), collapse = ", "), "\n")
}

cat("\n============================================================================\n")
cat("5. CLASSIFICATION HIÉRARCHIQUE ASCENDANTE (CAH)\n")
cat("============================================================================\n\n")

# CAH Ward
dist_matrix <- dist(data_scaled, method = "euclidean")
hc_ward <- hclust(dist_matrix, method = "ward.D2")

plot(hc_ward, main = "Dendrogramme (Ward)", sub = "", xlab = "") 

# Gains d'inertie
inertia_gain <- diff(hc_ward$height)
n_last <- min(15, length(inertia_gain))
print(data.frame(
  Fusion = (length(inertia_gain) - n_last + 1):length(inertia_gain),
  Gain_inertie = round(tail(inertia_gain, n_last), 2)
))

# Coupure
k_cah <- 4
cat("\nClasses CAH: k =", k_cah, "\n\n")
rect.hclust(hc_ward, k = k_cah, border = "red")
cah_clusters <- cutree(hc_ward, k = k_cah)
print(table(cah_clusters))

data_analysis$Cluster_CAH <- cah_clusters
for (i in 1:k_cah) {
  cluster_data <- data_analysis %>% filter(Cluster_CAH == i)
  cat("\nClasse CAH", i, "(n =", nrow(cluster_data), "):\n")
  print(round(colMeans(cluster_data[, vars_num]), 2))
}

cat("\n============================================================================\n")
cat("6. COMPARAISON\n")
cat("============================================================================\n\n")

print(table(data_analysis$Cluster_KMeans, data_analysis$Cluster_CAH))
cat("\nIndice de Rand ajusté:", round(adjustedRandIndex(data_analysis$Cluster_KMeans, data_analysis$Cluster_CAH), 3), "\n")

cat("============================================================================\n")
cat("FIN DE L'ANALYSE\n")
cat("============================================================================\n")
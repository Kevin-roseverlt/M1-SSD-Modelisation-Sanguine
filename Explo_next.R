setwd("~/M1-SSD-Modelisation-Sanguine")

library(Factoshiny)
library(FactoMineR)
library(tidyverse)
library(ggcorrplot)

data <- read.csv("data/dataset.csv")
head(data)

# Création du dataframe propre (sans texte)
df_clean <- read_csv("data/dataset.csv") %>%
  select(-Directory, -NO)

str(df_clean)
summary(df_clean)
X <- data[, 3:8]
Y <- data[, 9:13]

# Vérification de sécurité : on s'assure que X est bien un format standard
vars_input <- as.data.frame(X)
par(mar = c(3, 3, 3, 1)) 

par(mfrow=c(2,3))

for(i in 1:6){
  # 1. On vérifie si la colonne est bien numérique avant de tracer
  if(is.numeric( vars_input[[i]])) {
    hist( vars_input[[i]], 
          col="skyblue", 
          main=colnames( vars_input)[i], # Titre = Nom de la colonne
          xlab="Valeur", 
          breaks=30) # breaks=30 fait des barres plus fines, c'est plus joli
  } else {
    plot(1, 1, type="n", main=paste(colnames( vars_input)[i], "(Non Numérique)"))
    text(1, 1, "Erreur: Données Texte")
  }
}

# Vérification de sécurité : on s'assure que X est bien un format standard
vars_output <- as.data.frame(Y)

par(mfrow=c(2,3))

for(i in 1:5){
  # 1. On vérifie si la colonne est bien numérique avant de tracer
  if(is.numeric(vars_output[[i]])) {
    hist(vars_output[[i]], 
         col="brown", 
         main=colnames(vars_output)[i], # Titre = Nom de la colonne
         xlab="Valeur", 
         breaks=30) # breaks=30 fait des barres plus fines, c'est plus joli
  } else {
    plot(1, 1, type="n", main=paste(colnames(vars_output)[i], "(Non Numérique)"))
    text(1, 1, "Erreur: Données Texte")
  }
}

## COORÉLATION
library(corrplot)

cor_XY <- cor(vars_input, vars_output)

corrplot(cor_XY,
         method = "color",
         tl.col = "black",
         tl.srt = 45,
         addCoef.col = "black",
         col = colorRampPalette(c("blue", "white", "red"))(200))


# A. PEARSON (Linéaire)
# C'est ce qu'on a fait avant. Mesure les liens de type ligne droite.
corr_pearson <- cor(df_clean, method = "pearson")

p_pearson <- ggcorrplot(corr_pearson, method = "square", type = "lower", 
                        lab = TRUE, lab_size = 3, title = "Corrélation de PEARSON (Linéaire)",
                        colors = c("#E46726", "white", "#6D9EC1"))
print(p_pearson)

# B. SPEARMAN (Monotone / Rang)
# C'est nouveau ! Mesure si les variables "montent ensemble" même si ce n'est pas une ligne droite.
# Très utile si la relation est courbe.
corr_spearman <- cor(df_clean, method = "spearman")

p_spearman <- ggcorrplot(corr_spearman, method = "square", type = "lower", 
                         lab = TRUE, lab_size = 3, title = "Corrélation de SPEARMAN (Rang)",
                         colors = c("#E46726", "white", "#6D9EC1"))
print(p_spearman)


## NUAGES DE POINT ET REGRESSION SIMPLE

ggplot(data, aes(x = offplan_orientation, y = f)) +
  geom_point(alpha = 0.5) +
  geom_smooth(method = "lm") +
  labs(title = "Relation entre l'orientation et le signal f",
       x = "Orientation du globule",
       y = "Signal f") +
  theme_minimal()

ggplot(df_clean, aes(x = offplan_orientation, y = f)) +
  geom_point(alpha = 0.4) +
  # Modèle Polynomial degré 2 (Rouge) -> La Parabole
  geom_smooth(method = "lm", formula = y ~ poly(x, 2), color = "purple", se = FALSE) +
  labs(title = "Relation entre l'orientation et le signal f ") +
  theme_minimal()

ggplot(df_clean, aes(x =reduced_volume , y = h)) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", formula = y ~ x, color = "red", se = FALSE) +
  labs(title = "Relation entre le volume rduit et le maximum du signal h",
       x = " Volume reduit",
       y = "Max Signal h") +
  theme_minimal()  


# =====================================================================
# 1. SÉPARATION EN TRAIN / TEST (À faire AVANT de centrer/réduire)
# =====================================================================
set.seed(123) # Pour avoir toujours la même séparation
n_lignes <- nrow(vars_input)
index_train <- sample(1:n_lignes, 0.7 * n_lignes) # 80% pour l'entraînement

# Séparation des Inputs
X_train <- vars_input[index_train, ]
X_test  <- vars_input[-index_train, ]

# Séparation des Outputs (pour garder les cibles correspondantes)
Y_train <- vars_output[index_train, ]
Y_test  <- vars_output[-index_train, ]



# On prend exactement la paroi (20)
data_paroi <- df_clean[df_clean$radius == 20, ]

# On calcule la corrélation rigidité vs déformation au bord
cor_bord <- cor(data_paroi$shear_modulus, data_paroi$f)
print(paste("Corrélation au bord (radius=20) :", cor_bord))

# On compare avec le reste
data_reste <- df_clean[df_clean$radius < 20, ]
cor_reste <- cor(data_reste$shear_modulus, data_reste$f)
print(paste("Corrélation hors bord :", cor_reste))


# Création de deux groupes : "Bord" et "Approche"
df_clean$zone <- ifelse(df_clean$radius == 20, "Bord (20)", "Approche (<20)")

# Boxplot conditionnel
library(ggplot2)
ggplot(df_clean, aes(x = zone, y = f, fill = zone)) +
  geom_boxplot() +
  labs(title = "Impact de la paroi sur la variabilité de f")


# Création d'un groupe binaire : Paroi vs Reste
df_clean$type_trajectoire <- ifelse(df_clean$radius == 20, "Paroi (20 µm)", "Intérieur (<20 µm)")

# Histogramme empilé ou superposé
library(ggplot2)
ggplot(df_clean, aes(x = f, fill = type_trajectoire)) +
  geom_histogram(bins = 40, alpha = 0.6, position = "identity", color = "white") +
  scale_fill_manual(values = c("Paroi (20 µm)" = "#8B0000", "Intérieur (<20 µm)" = "#00BFFF")) +
  theme_minimal() +
  labs(title = "Décomposition de la distribution de f selon le Radius",
       x = "Filling Factor (f en %)",
       y = "Nombre de signaux",
       fill = "Position")



# Si votre dataframe s'appelle 'data'
# Pour voir la liste simple des modalités :
modalites <- unique(data$Directory)
print(modalites)

# Pour voir combien de fois chaque modalité apparaît (très utile en EDA) :
table(data$Directory)



# On se concentre uniquement sur la paroi
data_paroi <- df_clean[df_clean$radius == 20, ]

library(ggplot2)
ggplot(data_paroi, aes(x = shear_modulus, y = f, color = offplan_orientation)) +
  geom_point(alpha = 0.6) +
  scale_color_viridis_c() +
  theme_minimal() +
  labs(title = "Analyse fine à la paroi (Radius = 20)",
       subtitle = "La rigidité influence-t-elle f à orientation constante ?",
       x = "Rigidité (shear_modulus)",
       y = "Déformation (f)",
       color = "Orientation")




library(ggplot2)
#ggplot(data, aes(x = Directory, y = f, fill = Directory)) +
  geom_boxplot() +
  theme_minimal() +
  labs(title = "Comparaison de la déformation f par Répertoire",
       x = "Répertoire (Modalité)",
       y = "Filling Factor (f)")



library(ggplot2)

#ggplot(data, aes(x = Directory, y = f, color = Directory)) +
  geom_jitter(width = 0.2, alpha = 0.5) +  # width ajoute le "bruit" horizontal
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1)) + # Incline les noms si besoin
  labs(title = "Distribution de f par Répertoire",
       x = "Répertoire de simulation",
       y = "Filling Factor (f en %)")





# 1. Sélectionner les variables de sortie pour le clustering
#outputs <- df_clean[, c("f", "h", "pp", "rw", "wr")]

# 2. Centrer et réduire (OBLIGATOIRE pour K-means)
#outputs_scaled <- scale(outputs)

# 3. Lancer le K-means (testons 3 groupes comme dans la thèse : Normal, Rigide, Sphérique)
set.seed(123)
#clusters <- kmeans(outputs_scaled, centers = 3, nstart = 25)

# 4. Ajouter les clusters au dataframe pour analyse
#data$cluster <- as.factor(clusters$cluster)

# 5. Visualiser le résultat (par exemple f vs rw coloré par cluster)
library(ggplot2)
#ggplot(data, aes(x = rw, y = f, color = cluster)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Classification automatique des signaux par K-means")




df_clean$type_trajectoire <- ifelse(df_clean$radius == 20, "Paroi (20 µm)", "Intérieur (<20 µm)")

# Histogramme empilé ou superposé
library(ggplot2)
ggplot(df_clean, aes(x = pp, fill = type_trajectoire)) +
  geom_histogram(bins = 40, alpha = 0.6, position = "identity", color = "white") +
  scale_fill_manual(values = c("Paroi (20 µm)" = "#8B0000", "Intérieur (<20 µm)" = "#00BFFF")) +
  theme_minimal() +
  labs(title = "Décomposition de la distribution de pp selon le Radius",
       x = "peak position (pp en %)",
       y = "Nombre de signaux",
       fill = "distance entre le centre et la cellule")




library(ggplot2)
ggplot(df_clean, aes(x = wr, fill = type_trajectoire)) +
  geom_histogram(bins = 40, alpha = 0.6, position = "identity", color = "white") +
  scale_fill_manual(values = c("Paroi (20 µm)" = "#8B0000", "Intérieur (<20 µm)" = "#00BFFF")) +
  theme_minimal() +
  labs(title = "Décomposition de la distribution de wr selon le Radius",
       x = "width ratio (wr en %)",
       y = "Nombre de signaux",
       fill = "distance entre le centre et la cellule")


library(ggplot2)
ggplot(df_clean, aes(x = rw, fill = type_trajectoire)) +
  geom_histogram(bins = 40, alpha = 0.6, position = "identity", color = "white") +
  scale_fill_manual(values = c("Paroi (20 µm)" = "#8B0000", "Intérieur (<20 µm)" = "#00BFFF")) +
  theme_minimal() +
  labs(title = "Décomposition de la distribution de rw selon le Radius",
       x = " rise ridth(rw en microseconde)",
       y = "Nombre de signaux",
       fill = "distance entre le centre et la cellule")

ggplot(df_clean, aes(x = f, fill = type_trajectoire)) +
  geom_histogram(bins = 40, alpha = 0.6, position = "identity", color = "white") +
  scale_fill_manual(values = c("Paroi (20 µm)" = "#8B0000", "Intérieur (<20 µm)" = "#00BFFF")) +
  theme_minimal() +
  labs(title = "Décomposition de la distribution de f selon le Radius",
       x = " share factor(f) en %",
       y = "Nombre de signaux",
       fill = "distance entre le centre et la cellule")

ggplot(df_clean, aes(x = h, fill = type_trajectoire)) +
  geom_histogram(bins = 40, alpha = 0.6, position = "identity", color = "white") +
  scale_fill_manual(values = c("Paroi (20 µm)" = "#8B0000", "Intérieur (<20 µm)" = "#00BFFF")) +
  theme_minimal() +
  labs(title = "Décomposition de la distribution de f selon le Radius",
       x = " le signal maximal(h) en ohm",
       y = "Nombre de signaux",
       fill = "distance entre le centre et la cellule")

## Nuage de point ##
library(ggplot2)

# On isole la paroi (le mystère est ici)
data_paroi <- df_clean[df_clean$radius == 20, ]

# On cherche si l'orientation explique les deux pics rouges
ggplot(data_paroi, aes(x = pp, y = offplan_orientation)) +
  geom_point(alpha = 0.5, color = "#8B0000") +
  theme_minimal() +
  labs(title = "Explication de la bimodalité du PP à la paroi",
       x = "Peak Position (pp en %)",
       y = "Orientation initiale (Radians)")



ggplot(data_paroi, aes(x = pp, y = shear_modulus)) +
  geom_point(alpha = 0.5, color = "#00008B") + # Bleu foncé pour changer
  theme_minimal() +
  labs(title = "La Rigidité explique-t-elle la position du pic à la paroi ?",
       x = "Peak Position (pp en %)",
       y = "Shear Modulus (Pa.m)")


ggplot(data_paroi, aes(x = pp, y = reduced_volume)) +
  geom_point(alpha = 0.5, color = "darkgreen") +
  theme_minimal()

ggplot(data_paroi, aes(x = pp, y = viscosity_ratio)) +
  geom_point(alpha = 0.5, color = "darkgreen") +
  theme_minimal()

ggplot(data_paroi, aes(x = pp, y = membrane_viscosity)) +
  geom_point(alpha = 0.5, color = "darkgreen") +
  theme_minimal()


ggplot(data_paroi, aes(x = pp, y = rw)) +
  geom_point(alpha = 0.5, color = "purple") +
  theme_minimal()

ggplot(data_paroi, aes(x = pp, y = h)) +
  geom_point(alpha = 0.5, color = "purple") +
  theme_minimal()

ggplot(data_paroi, aes(x = pp, y = f)) +
  geom_point(alpha = 0.5, color = "purple") +
  theme_minimal()

ggplot(data_paroi, aes(x = pp, y = wr)) +
  geom_point(alpha = 0.5, color = "purple") +
  theme_minimal()


# On crée une variable qui combine l'orientation et la forme (deux facteurs physiques majeurs)
# On utilise des couleurs pour voir si les "blocs" se séparent
ggplot(data_paroi, aes(x = pp, y = f, color = offplan_orientation)) +
  geom_point(alpha = 0.6) +
  scale_color_viridis_c() + # Palette de couleur continue pour l'orientation
  facet_wrap(~(reduced_volume > 0.75)) + # On sépare les cellules "disques" des cellules "sphériques"
  theme_minimal() +
  labs(title = "Analyse combinée : Orientation et Sphéricité",
       subtitle = "Le trou à pp=20 est-il lié à une bascule de régime ?",
       x = "Peak Position (pp)", y = "Filling Factor (f)")




library(ggplot2)

# 1. On prépare les données : on transforme shear_modulus en facteur pour le facettage
# On simplifie les étiquettes pour la lisibilité
data_paroi$Gs_label <- cut(data_paroi$shear_modulus, breaks = 5,
                              labels = c("Très Souple", "Souple", "Moyen", "Rigide", "Très Rigide"))

# 2. Graphique d'interaction
ggplot(data_paroi, aes(x = pp, y = f, color = offplan_orientation)) +
  geom_point(alpha = 0.6, size = 2) +
  facet_wrap(~Gs_label) + # Une fenêtre par niveau de rigidité
  scale_color_viridis_c(option = "plasma") + # Palette contrastée pour l'orientation
  theme_minimal() +
  labs(title = "Interaction Rigidité (Gs) x Orientation sur la bimodalité du PP",
       subtitle = "Le trou à pp=20 est-il comblé dans certaines conditions mécaniques ?",
       x = "Position du Pic (pp en %)",
       y = "Déformation (f en %)",
       color = "Orientation (rad)")





















library(ggplot2)
library(patchwork)

# 1. Création de la variable de régime (le trou est entre 20 et 25)
data_paroi$regime_pp <- ifelse(data_paroi$pp < 20, "Précoce (<20%)", "Tardif (>25%)")

# 2. On sélectionne les interactions les plus probables physiquement
# Interaction A : Géométrie vs Rigidité
p1 <- ggplot(data_paroi, aes(x = offplan_orientation, y = shear_modulus, color = regime_pp)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Orientation x Rigidité", x = "Orientation (rad)", y = "Gs (Pa.m)") +
  theme(legend.position = "none")

# Interaction B : Géométrie vs Forme
p2 <- ggplot(data_paroi, aes(x = offplan_orientation, y = reduced_volume, color = regime_pp)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Orientation x Sphéricité", x = "Orientation (rad)", y = "Q") +
  theme(legend.position = "none")

# Interaction C : Rigidité vs Viscosité interne
p3 <- ggplot(data_paroi, aes(x = shear_modulus, y = viscosity_ratio, color = regime_pp)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Rigidité x Viscosité", x = "Gs (Pa.m)", y = "Visc. Ratio") +
  theme(legend.position = "none")

# Interaction D : Forme vs Viscosité interne
p4 <- ggplot(data_paroi, aes(x = reduced_volume, y = viscosity_ratio, color = regime_pp)) +
  geom_point(alpha = 0.6) +
  theme_minimal() +
  labs(title = "Sphéricité x Viscosité", x = "Q", y = "Visc. Ratio")

# Affichage de la grille 2x2
(p1 | p2) / (p3 | p4)




# pp vs shear_modulus with color = offplan_orientation for radius =20

library(ggplot2)
library(viridis)

# On utilise les données de la paroi (radius = 20)
ggplot(data_paroi, aes(x = pp, y = shear_modulus, color = offplan_orientation)) +
  geom_point(alpha = 0.7, size = 2) +
  # Palette de couleur continue pour l'orientation (le "moteur" du phénomène)
  scale_color_viridis_c(option = "plasma") + 
  theme_minimal() +
  labs(title = "Interaction : Position du Pic vs Rigidité (Radius = 20)",
       subtitle = "Coloration par l'Orientation initiale (en radians)",
       x = "Peak Position (pp en %)",
       y = "Shear Modulus (Gs en Pa.m)",
       color = "Orientation")


# hist of pp color=orientation for radius=20

library(ggplot2)

# 1. On prépare les catégories d'orientation pour le remplissage (fill)
# On utilise des seuils basés sur les paliers vus précédemment
data_paroi$orient_cat <- cut(data_paroi$offplan_orientation, 
                             breaks = c(-Inf, 0.1, 0.9, 1.6, Inf),
                             labels = c("Face (≈0 rad)", "Oblique (≈0.8 rad)", "Tranche (≈1.5 rad)", "Retourné (>1.6 rad)"))

# 2. Histogramme empilé
ggplot(data_paroi, aes(x = pp, fill = orient_cat)) +
  geom_histogram(bins = 50, color = "white", alpha = 0.8) +
  scale_fill_brewer(palette = "RdYlBu") + # Palette contrastée
  theme_minimal() +
  labs(title = "Structure du Peak Position selon l'Orientation",
       subtitle = "Radius = 20 µm : Qui compose les deux pics de l'histogramme ?",
       x = "Peak Position (pp en %)",
       y = "Nombre de signaux",
       fill = "Orientation initiale")



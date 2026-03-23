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
index_train <- sample(1:n_lignes, 0.8 * n_lignes) # 80% pour l'entraînement

# Séparation des Inputs
X_train <- vars_input[index_train, ]
X_test  <- vars_input[-index_train, ]

# Séparation des Outputs (pour garder les cibles correspondantes)
Y_train <- vars_output[index_train, ]
Y_test  <- vars_output[-index_train, ]

# =====================================================================
# 2. CALCUL DES PARAMÈTRES (Moyenne & Ecart-type) SUR LE TRAIN
# =====================================================================
# On utilise apply() colonne par colonne (MARGIN = 2) sur X_train
moyennes_train <- apply(X_train, MARGIN = 2, FUN = mean)
ecarts_train   <- apply(X_train, MARGIN = 2, FUN = sd)

# =====================================================================
# 3. CENTRAGE ET RÉDUCTION DE X_train AVEC sweep()
# =====================================================================
# A. Centrage : on soustrait les moyennes de chaque colonne
X_train_centered <- sweep(X_train, MARGIN = 2, STATS = moyennes_train, FUN = "-")

# B. Réduction : on divise par les écart-types
X_train_scaled <- sweep(X_train_centered, MARGIN = 2, STATS = ecarts_train, FUN = "/")

# =====================================================================
# 4. CENTRAGE ET RÉDUCTION DE X_test (SANS TRICHER !)
# =====================================================================
# On applique strictement les moyennes et écart-types calculés sur le Train
# A. Centrage
X_test_centered <- sweep(X_test, MARGIN = 2, STATS = moyennes_train, FUN = "-")

# B. Réduction
X_test_scaled <- sweep(X_test_centered, MARGIN = 2, STATS = ecarts_train, FUN = "/")


# modeles linéaire multiple #

# 1. On rassemble les X standardisés et le Y ciblé (f) dans un seul dataframe de TRAIN
train_data_modele <- cbind(X_train_scaled, f = Y_train$f)
modele_global <- lm(f ~ radius + offplan_orientation + reduced_volume + shear_modulus + viscosity_ratio + membrane_viscosity, data = train_data_modele)
summary(modele_global)


## SÉLECTION AUTOMATIQUE (Stepwise "Both")

# On crée un tableau propre pour la modélisation
train_data_for_models <- cbind(X_train_scaled, f = Y_train$f)


# -----------------------------------------------------------------------------
#  DÉFINITION DES MODÈLES EXTRÊMES
# -----------------------------------------------------------------------------

# Modèle VIDE (Intercept seul) : La pire prédiction (juste la moyenne)
model_null <- lm(f ~ 1, data = train_data_for_models)

# Modèle COMPLET (Toutes les variables) : Le point de départ
model_full <- lm(f ~ ., data = train_data_for_models) # Le "." veut dire "toutes les autres colonnes"

print("--- Résumé du Modèle COMPLET (Toutes variables) ---")
summary(model_full)


# -----------------------------------------------------------------------------
# SÉLECTION AUTOMATIQUE (Méthode Stepwise AIC)
# -----------------------------------------------------------------------------
# La fonction step() va chercher le meilleur équilibre entre Erreur et Complexité
# direction="both" : Il peut ajouter ou enlever des variables
print("--- Démarrage de la sélection Stepwise ---")

model_best <- step(model_full, direction = "both", trace = 0) 
# (trace=0 cache les calculs intermédiaires, mets trace=1 pour voir le travail de R)

print("--- RÉSULTAT FINAL : MEILLEUR MODÈLE SÉLECTIONNÉ ---")
summary(model_best)



# -----------------------------------------------------------------------------
# 4. COMPARAISON DES CRITÈRES
# -----------------------------------------------------------------------------
library(tidyverse)  # Pour bind_rows, select, mutate
library(broom)      # Pour glance (extraire les R2 et AIC)

# On compare le modèle avec tout (Full) et le modèle optimisé (Best)

# Fonction pour extraire les critères
get_criteria <- function(model, name) {
  glance(model) %>% 
    select(adj.r.squared, AIC, BIC, sigma) %>% # sigma est l'erreur résiduelle (RMSE)
    mutate(Modele = name) %>%
    relocate(Modele)
}

comparaison <- bind_rows(
  get_criteria(model_full, "Modèle lineaire Complet (6 vars)"),
  get_criteria(model_best, "Modèle Sélectionné (Stepwise)")
)

print(comparaison)




# -----------------------------------------------------------------------------
# 2. Le Calcul de l'ACP (La commande la plus importante)
# -----------------------------------------------------------------------------
res.pca <- PCA(df_clean, 
               scale.unit = TRUE,  # TRES IMPORTANT : Centrer-Réduire
               graph = FALSE)      # On n'affiche pas les graphes moches par défaut


# -----------------------------------------------------------------------------
# 3. Visualisation 1 : L'Éboulis des Valeurs Propres (Scree Plot)
# -----------------------------------------------------------------------------
# Sert à voir combien d'axes (dimensions) résument l'information.
plot_eig <- fviz_eig(res.pca, addlabels = TRUE, ylim = c(0, 50)) +
  labs(title = "Combien d'inertie est expliquée par chaque axe ?")

print(plot_eig)


res.PCA<-PCA(df_clean, scale.unit = TRUE, graph=FALSE)
summary(res.PCA)

# Dim1 et Dim2
res.PCA<-PCA(df_clean,scale.unit = TRUE, graph=FALSE)
plot.PCA(res.PCA,choix='var')

# Dim1 et Dim3
res.PCA<-PCA(df_clean,scale.unit = TRUE, graph=FALSE)
plot.PCA(res.PCA,axes=c(1,3),choix='var')

# Dim1 et Dim4
res.PCA<-PCA(df_clean,scale.unit = TRUE, graph=FALSE)
plot.PCA(res.PCA,axes=c(1,4),choix='var',cex=1.4,cex.main=1.4,cex.axis=1.4)



# Dim2 et Dim3
res.PCA<-PCA(df_clean,scale.unit = TRUE, graph=FALSE)
plot.PCA(res.PCA,axes=c(2,3),choix='var')


# Dim 2 et Dim4
res.PCA<-PCA(df_clean,scale.unit = TRUE, graph=FALSE)
plot.PCA(res.PCA,axes=c(2,4),choix='var',cex=1.4,cex.main=1.4,cex.axis=1.4)



# Dim3 et Dim4
res.PCA<-PCA(df_clean,scale.unit = TRUE, graph=FALSE)
plot.PCA(res.PCA,axes=c(3,4),choix='var',cex=1.4,cex.main=1.4,cex.ax =1.4)


res.PCA<-PCA(df_clean,scale.unit = TRUE, graph=FALSE)
dimdesc(res.PCA)

res.PCA<-PCA(df_clean,scale.unit = TRUE, graph=TRUE)
summary(res.PCA)


## MODELE POLYNOMIAL 

# 1. On crée le dataframe d'entraînement complet
train_poly <- cbind(X_train_scaled, f = Y_train$f)

# -----------------------------------------------------------------------------
# 2. MODÈLE POLYNOMIAL "À LA MAIN" (Saturé)
# On inclut TOUT : les 6 variables, leurs 15 interactions et leurs 6 carrés.
# C'est le modèle le plus complexe possible (modèle "Full").
# -----------------------------------------------------------------------------
model_poly_MANUEL <- lm(f ~ .^2 + 
                          I(viscosity_ratio^2) + 
                          I(shear_modulus^2) + 
                          I(reduced_volume^2) + 
                          I(offplan_orientation^2) + 
                          I(membrane_viscosity^2) + 
                          I(radius^2), 
                        data = train_poly)
summary(model_poly_MANUEL)

# -----------------------------------------------------------------------------
# 3. MODÈLE POLYNOMIAL "AUTOMATIQUE" (Optimisé)
# On laisse l'algorithme step() supprimer les termes qui ne sont pas 
# statistiquement utiles selon le critère AIC.
# -----------------------------------------------------------------------------
model_poly_AUTO <- step(model_poly_MANUEL, direction = "both", trace = 0)
summary(model_poly_AUTO)
# -----------------------------------------------------------------------------
# 4. COMPARAISON DES DEUX STRATÉGIES
# -----------------------------------------------------------------------------
library(broom)
library(dplyr)

comparaison_poly <- bind_rows(
  glance(model_poly_MANUEL) %>% mutate(Strategie = "Polynomial Complet (Manuel)"),
  glance(model_poly_AUTO)   %>% mutate(Strategie = "Polynomial Sélectionné (Auto)")
) %>%
  select(Strategie, adj.r.squared, AIC, BIC, sigma)

# Affichage du résultat
print(comparaison_poly)
 

























# Projet M1 SSD : Analyseurs Sanguins & Globules Rouges

**Exploration du lien entre les propriétés des globules rouges et le signal mesuré dans les analyseurs sanguins.**

## 🎯 Description du projet / Objectif

Ce projet s'inscrit dans le cadre du Master 1 SSD (2025-2026). Il analyse la relation complexe entre les **propriétés physiques** des globules rouges (volume, viscosité, forme) et les **signaux électriques** ( appelés pulses )  mesurés par les automates d'hématologie modernes (principe de Coulter).

L'objectif est de remettre en question et d'améliorer l'hypothèse classique   en utilisant des méthodes statistiques avancées sur des données de simulation.

Les 2 objectifs principaux sont :
*   **Analyse Exploratoire :** Comprendre les liens entre la variabilité des globules (entrées) et le signal (sorties) via réduction de dimension et clustering.
*   **Modélisation  :** Prédire les caractéristiques du signal à partir des propriétés de la cellule (Régression Linéaire, Analyse de sensibilité).

---

## 👥 Membres de l'équipe et rôles

| Nom | Rôle Principal |
| :--- | :--- |
| **Yonkeu Waya Kevin-Roseverlt Et Djosso Espérance** | Gestion des données, Analyse exploratoire & Pipeline GitHub |
| **Yonkeu Waya Kevin-Roseverlt** | Modélisation statistique & Rédaction |

*(Note : Les tâches de modélisation et d'analyse seront effectuées en collaboration étroite sur l'ensemble du projet)*

---

## 💾 Sources de données

Les données utilisées ne sont pas cliniques mais issues de **simulations numériques complexes** (Interaction Fluide-Structure).

*   **Source :** Travaux de thèse de P. Taraconat (2020), Université de Montpellier / IMAG / Horiba.
*   **Nature des données :** Tableaux de valeurs simulant le passage de cellules dans un micro-orifice.
*   **Contenu :**
    *   *Entrées :* Volume réduit, ratio de viscosité, viscosité membranaire, rayon, orientation, module de cisaillement.
    *   *Sorties :* hauteur maximale du pulse, platitude, rapport de temps, position relative du pic, durée de passage.

---

## 🛠 Choix des langages et packages

**Langage principal :** R

*   **tidyverse :** Suite d'outils incontournable (dplyr, readr) pour la manipulation et le nettoyage des données.
*   **ggplot2 :** Création de graphiques avancés et professionnels.
*   **FactoMineR & factoextra :** Référence (notamment en France) pour l'Analyse en Composantes Principales (ACP) et le Clustering.
*   **caret / randomForest :** Pour la modélisation statistique (Régression) et le Machine Learning (Problème inverse).
*   **RMarkdown / Quarto :** Pour la génération de rapports automatisés et la reproductibilité.
*   **git / github :** Versioning et gestion collaborative du projet.
## ⚙️ Pipeline général

1.  **Ingestion des données :** Chargement du dataset `dataset.csv` et vérification de l'intégrité.
2.  **Nettoyage (Preprocessing) :** Gestion des valeurs aberrantes, normalisation des variables.
3.  **Analyse Exploratoire (EDA) :**
    *   Matrices de corrélation.
    *   Visualisation de l'effet du "rayon" sur le pulse.
    *   Analyse en Composantes Principales (ACP).
4.  **Modélisation Statistique :** Mise en place de modèles de régression pour quantifier la sensibilité des paramètres.
5.  **Rendu :** Rédaction du rapport final et synthèse des résultats.

---

## References

 [1] Wikimedia Commons, Coulter Z1 particle counter. [En ligne]. URL : https://commons. wikimedia.org/wiki/File:coulter_counter.jpg, consulté le 16 juillet 2026.
 
[2] P. Taraconat. Application of numerical simulation for a better characterization of red bloodcells by impedance measurement. Thèse de doctorat, Université de Montpellier, 2020.

[3] M. Chavent. Modélisation Statistique – Chapitre 2 : Analyse en Composantes Principales. Université de Bordeaux. https://marie-chavent.perso.math.cnrs.fr/wp-content/uploads/2013/10/ModStat_C2.pdf

[4] P. Besse. Wikistat : Sélection de modèles en régression linéaire. INSA Toulouse. https:
//www.math.univ-toulouse.fr/~besse/Wikistat/pdf/st-m-app-linSelect.pdf

[5] M. Champion. Apprentissage Statistique – Chapitre 2 : Régression Linéaire et Sélection de
variables. Université de Paris. https://magalichampion.github.io/assets/pdf/Chap2_ML.
pdf

[6] L. Belzile. Analyse multidimensionnelle appliquée : Sélection de modèles. HEC Montréal.
https://lbelzile.github.io/math60602/selectionmodeles.html

[7] https://hal.science/hal-05076109v1/file/La_regression_dans_la_pratique.pdf

[8] Arnaud Guyader. Régression linéaire. Cours de Master de Statistique, Université Rennes 2. https://perso.lpsm.paris/~aguyader/files/teaching/Regression.pdf

[9] https://www.numberanalytics.com/blog/regression-analysis-orthogonality

[10] P-A. Cornillon et E. Matzner-Løber. Régression avec R. Springer-Verlag, Paris, 2010.



# 🌍 Projet Classification – Analyse Socio-Économique Multivariée

![R](https://img.shields.io/badge/R-276DC3?logo=r&logoColor=white)
![Clustering](https://img.shields.io/badge/Machine%20Learning-Clustering-blue)
![ACP](https://img.shields.io/badge/Statistiques-ACP-orange)
![Data Science](https://img.shields.io/badge/Data%20Science-Social%20Sciences-green)

## 📌 Contexte

Dans le cadre de ma Licence Professionnelle Data Mining, j’ai réalisé un projet d’analyse statistique visant à classifier des pays selon différents indicateurs socio-économiques.

L’objectif est d’identifier des **profils de développement homogènes** à l’aide de méthodes statistiques multivariées et de techniques de clustering non supervisé.

Ce projet s’inscrit dans ma volonté d’appliquer la **data science aux sciences sociales et à l’économie du développement**.

---

## 🎯 Objectifs du projet

- Explorer et nettoyer des données socio-économiques internationales
- Réaliser une analyse descriptive approfondie
- Étudier les corrélations entre indicateurs
- Réduire la dimension via une **Analyse en Composantes Principales (ACP)**
- Appliquer des méthodes de **clustering** :
  - K-Means
  - Classification Ascendante Hiérarchique (méthode de Ward)
- Comparer les partitions obtenues (Adjusted Rand Index)

---

## 📊 Données utilisées

Les données proviennent de bases internationales publiques et couvrent des indicateurs tels que :

- PIB par habitant  
- Indice de Développement Humain (IDH)  
- Dépenses militaires (% du PIB)  
- Indice de corruption politique  
- Taux d’homicide  
- Travail des enfants  

Ces variables permettent de capturer des dimensions économiques, sociales et institutionnelles du développement.

---

## 🛠️ Méthodologie

### 1️⃣ Préparation des données
- Nettoyage
- Fusion des bases
- Gestion des valeurs manquantes
- Standardisation des variables

### 2️⃣ Analyse descriptive
- Moyennes, écarts-types, coefficients de variation
- Matrice de corrélation

### 3️⃣ Réduction de dimension
- Analyse en Composantes Principales (ACP)
- Interprétation des axes factoriels
- Visualisation des pays sur le plan principal

### 4️⃣ Clustering
- Détermination du nombre optimal de classes (méthode du coude + silhouette)
- K-Means
- CAH (Ward)
- Comparaison des résultats

---

## 📈 Résultats

Le projet met en évidence :

- Des regroupements cohérents de pays selon leur niveau de développement
- Une forte structuration autour de dimensions liées au revenu, au capital humain et aux institutions
- Une cohérence significative entre les méthodes K-Means et CAH

L’analyse montre comment les outils quantitatifs permettent d’objectiver les dynamiques socio-économiques internationales.

---

## 💻 Technologies utilisées

- **R**
- dplyr
- tidyr
- FactoMineR
- factoextra
- cluster
- mclust

---

## 🚀 Lancer le projet

### 1️⃣ Installer les dépendances

```r
install.packages(c(
  "dplyr","tidyr","magrittr",
  "FactoMineR","factoextra",
  "cluster","vtable","mclust"
))
````

### 2️⃣ Placer les fichiers CSV dans le dossier :

```
Projet_S3/
```

### 3️⃣ Exécuter le script :

```bash
Rscript analyse_complete.R
```

---

## 🧠 Compétences mobilisées

* Analyse statistique multivariée
* ACP
* Clustering non supervisé
* Analyse exploratoire de données (EDA)
* Interprétation économique des résultats
* Visualisation statistique

---

## 📌 Perspectives

Ce projet illustre ma volonté de mobiliser les outils de la data science pour analyser des problématiques économiques et sociales internationales.

Il constitue une première étape vers des travaux plus approfondis en :

* Économie du développement
* Analyse quantitative des politiques publiques
* Data science appliquée aux sciences sociales

---

## 👤 Auteur

 [Ibrahima Bah](https://github.com/bahEzope224)


# 📘 **README — Projet Boston Rentals (TD Stockage Objet Multi‑Groupe)**

## 🎯 Objectif du projet

Ce projet a pour but d’initier les étudiants à l’usage d’un **stockage objet** (S3 / MinIO / GCS) dans un contexte multi‑groupe.
Chaque groupe dispose d’un **espace isolé** dans un bucket, et doit y déposer des fichiers correspondant à l’année qui lui est attribuée.

```mermaid
flowchart LR

    %% --- SOURCE COMMUNE CSV ---
    SRC["📦 Source commune<br/>Fichiers .csv.zip<br/><i>(à convertir en .parquet)</i>"]

    %% --- GROUPES ---
    subgraph G1["Groupe 2019"]
        A1["Élève A"]
        A2["Élève B"]
    end

    subgraph G2["Groupe 2020"]
        B1["Élève C"]
        B2["Élève D"]
        B3["Élève E"]
    end

    subgraph G3["Groupe 2021"]
        C1["Élève F"]
        C2["Élève G"]
    end

    %% --- BUCKET + ARBORESCENCE ---
    subgraph BKT["Bucket s3://bike-colab"]
        direction TB
        R["rentals/"]
        Y19["year=2019/"]
        Y20["year=2020/"]
        Y21["year=2021/"]
        R --> Y19
        R --> Y20
        R --> Y21
    end

    %% --- SOURCE COMMUNE -> GROUPES ---
    SRC -->|lit 2019| G1
    SRC -->|lit 2020| G2
    SRC -->|lit 2021| G3

    %% --- GROUPES -> BUCKET (ÉCRITURE) ---
    G1 -->|Dépose .parquet| Y19
    G2 -->|Dépose .parquet| Y20
    G3 -->|Dépose .parquet| Y21

    %% --- LECTURE GLOBALE DU BUCKET ---
    G1 -. Lecture globale .-> R
    G2 -. Lecture globale .-> R
    G3 -. Lecture globale .-> R
```

Le TD permet de découvrir :

- la structure d’un bucket objet
- les préfixes (pseudo‑répertoires)
- les politiques d’accès (IAM / Policies S3)
- l’utilisation d’outils en ligne de commande (`aws s3`, `mc`, `gsutil`)
- la gestion de credentials
- la séparation des permissions par groupe

---

## 🗂️ Structure du bucket

Le bucket contient un dossier `rentals/` avec un sous‑répertoire par année :

```
boston-miage/
└── rentals/
    ├── year=2015/
    ├── year=2016/
    ├── year=2017/
    ...
    └── year=2025/
```

Chaque groupe est associé à **une seule année**, par exemple :

- Groupe 2015 → `rentals/year=2015/`
- Groupe 2020 → `rentals/year=2020/`
- Groupe 2025 → `rentals/year=2025/`

---

## 🔐 Gestion des accès

Chaque groupe dispose :

- d’un **compte utilisateur** (AWS IAM, MinIO User, ou Service Account GCP)
- d’une **policy** limitant strictement l’accès à son préfixe

Exemple de restriction :

```
Groupe 2020 → accès uniquement à s3://boston-miage/rentals/year=2020/*
```

Les groupes **ne peuvent pas** :

- lire les données des autres groupes
- écrire dans les dossiers des autres groupes
- lister l’ensemble du bucket

---

## 🛠️ Scripts fournis

### ✔️ Script d’initialisation
Il crée :

- le bucket
- un utilisateur par année (2015 → 2025)
- une policy par année
- les credentials associés
- l’attachement des policies aux utilisateurs

Des versions existent pour :

- **AWS** (IAM + S3)
- **MinIO** (users + policies)
- **GCP** (service accounts + IAM Conditions) — *mais limité par les contraintes du tenant entreprise*

### ✔️ Script de nettoyage
Il supprime :

- les utilisateurs
- les policies
- les credentials
- le bucket et son contenu

---

## 🧪 Travail demandé aux étudiants

Chaque groupe doit :

1. Configurer ses credentials (`aws configure`, variables d’environnement, ou `mc alias set`)
2. Vérifier qu’il peut lister **uniquement** son dossier
3. Déposer un fichier `data.parquet` dans son préfixe
4. Lire ce fichier depuis un notebook ou un script Python
5. Tester les erreurs d’accès en essayant d’aller dans un dossier non autorisé

---

## 🚀 Technologies possibles

Le TD peut être réalisé avec :

- **AWS S3** (le plus réaliste)
- **MinIO** (le plus simple à déployer en local)
- **GCP** (si le tenant autorise les identités et les clés)

Les commandes sont compatibles avec :

- `aws s3 cp`
- `mc cp`
- `boto3` (Python)
- `s3fs` / `pandas` / `pyarrow`

---

## 📦 Exemple de commande pour un groupe

### Upload d’un fichier :

```bash
aws s3 cp data.parquet s3://boston-miage/rentals/year=2020/
```

### Lecture du contenu du dossier :

```bash
aws s3 ls s3://boston-miage/rentals/year=2020/
```

---

## 🧹 Nettoyage

Le script de ménage permet de :

- supprimer tous les utilisateurs
- supprimer toutes les policies
- vider et supprimer le bucket

Cela permet de réinitialiser l’environnement entre deux sessions de TD.

---

## 📝 Notes pédagogiques

- Le stockage objet **n’a pas de répertoires réels**, uniquement des préfixes.
- Les permissions se font **au niveau du préfixe**, pas du dossier.
- Les credentials sont **indépendants** des comptes système.
- Les policies S3 sont **déclaratives** et très lisibles.
- MinIO est un excellent terrain d’expérimentation car il est **S3‑compatible** et **sans contraintes d’organisation**.

## Setup & cnx to the cloud providers

### aws

- aws cli
  - windows: `msiexec.exe /i https://awscli.amazonaws.com/AWSCLIV2.msi`
  - other: cf. [aws install page](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- 1st connexion: `aws configure`
    ```bash
    AWS Access Key ID [None]: AKIAxxxxxxxxxxxx
    AWS Secret Access Key [None]: xxxxxxxxxxxxxxxxxxxxx
    Default region name [None]: eu-west-3 # Paris
    Default output format [None]: json
    ```
- valider : `aws s3 ls`

### MinIO

#### Podman (alternative à docker)

cf. [install podman](https://podman.io/docs/installation)


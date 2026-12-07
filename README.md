# Databricks Medallion Pipeline (Bronze → Silver → Gold)

Pipeline de données construit sur **Databricks Free Edition** : ingestion de fichiers CSV, nettoyage, agrégation, puis automatisation, en deux versions :

1. **Impérative** : notebooks SQL orchestrés par un **Lakeflow Job** à deux tâches dépendantes.
2. **Déclarative** : le même pipeline en 3 instructions avec **Spark Declarative Pipelines** (streaming table, materialized views, expectations).

Réalisé dans le cadre du cours *Get Started with Databricks for Data Engineering* (Databricks Academy).

## Architecture

```mermaid
flowchart LR
    A[Fichiers CSV<br/>Volume Unity Catalog] -->|COPY INTO<br/>incrémental| B[(Bronze<br/>données brutes)]
    B -->|nettoyage<br/>UPPER, horodatage| C[(Silver<br/>données propres)]
    C -->|GROUP BY Role| D[(Gold<br/>employés par rôle)]
```

| Couche | Table | Rôle |
|---|---|---|
| Bronze | `current_employees_bronze` | Données brutes, telles qu'ingérées |
| Silver | `current_employees_silver` | Rôles normalisés, horodatage de traitement |
| Gold | `total_roles_gold` | Nombre d'employés par rôle |

## Contenu du dépôt

```
data/
  employees.csv            # 4 employés
  employees2.csv           # 2 nouveaux employés (test de l'ingestion incrémentale)
notebooks/
  01_bronze_ingestion.sql  # COPY INTO vers la Bronze (tâche 1 du Job)
  02_silver_gold.sql       # Silver puis Gold (tâche 2 du Job)
  03_audit_time_travel.sql # DESCRIBE HISTORY, VERSION AS OF, contrôle qualité
pipelines/
  medallion_sdp.sql        # Version déclarative (Spark Declarative Pipelines)
```

Les fichiers `.sql` des notebooks sont au format source Databricks : ils peuvent être importés directement comme notebooks (Workspace → Import).

## Notions mises en œuvre

- **Unity Catalog** : espace de nommage `catalog.schema.table`, volumes pour les fichiers bruts.
- **Delta Lake** : journal des transactions, `DESCRIBE HISTORY`, time travel (`VERSION AS OF`), `RESTORE`.
- **COPY INTO** : ingestion incrémentale et idempotente (relancer ne recharge pas les fichiers déjà chargés).
- **Architecture Médaillon** : Bronze → Silver → Gold.
- **Lakeflow Jobs** : 2 tâches avec dépendance (la tâche Silver-Gold ne s'exécute que si la tâche Bronze réussit).
- **Spark Declarative Pipelines** : streaming table (Bronze), materialized views (Silver, Gold), expectations de qualité (`CONSTRAINT ... EXPECT`).

## Reproduire le projet

1. Créer un compte gratuit [Databricks Free Edition](https://www.databricks.com/learn/free-edition).
2. Créer un catalogue, un schéma et un volume `myfiles`, puis y déposer les fichiers du dossier `data/`.
3. Importer les notebooks, adapter `USE CATALOG` / `USE SCHEMA` et les chemins `/Volumes/...` à votre environnement.
4. Exécuter `01` puis `02` (calcul **Serverless**), ou créer un **Job** avec ces deux notebooks comme tâches dépendantes.
5. Pour la version déclarative : *Jobs & Pipelines → Create → ETL Pipeline*, ajouter `pipelines/medallion_sdp.sql` comme fichier source, puis *Run pipeline*.

## Résultat (Gold)

| Role | TotalEmployees |
|---|---|
| DATA ENGINEER | 2 |
| DATA ANALYST | 2 |
| ML ENGINEER | 1 |
| DATA SCIENTIST | 1 |

Les versions impérative (Job) et déclarative (SDP) produisent le même résultat ; les deux expectations de qualité sont respectées à 100 %.

## Problème rencontré et résolu

Le Job échouait à chaque exécution avec une erreur de schéma (colonne inattendue dans la Bronze).
En lisant le message d'erreur, j'ai identifié la cause : des fichiers non-CSV présents dans le volume d'ingestion étaient lus comme des données.
J'ai comparé le contenu du volume avec les fichiers attendus, supprimé les fichiers parasites et la table corrompue, puis relancé le Job, qui est passé au vert.
Depuis, l'ingestion filtre les fichiers en entrée avec `PATTERN = '*.csv'`.

## Certifications associées

- Databricks Fundamentals Accreditation (déc. 2026)
- Databricks Generative AI Fundamentals Accreditation (déc. 2026)

---
Ivan Beauvillier Wokfa — élève ingénieur Data Engineering, ESEO Paris

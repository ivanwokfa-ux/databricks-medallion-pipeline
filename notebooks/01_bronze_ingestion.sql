-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 01 — Bronze : ingestion incrémentale des fichiers CSV
-- MAGIC
-- MAGIC Charge les fichiers CSV déposés dans un **volume Unity Catalog** vers une table Delta **Bronze** (données brutes).
-- MAGIC
-- MAGIC - `COPY INTO` est **idempotent** : relancé, il ne recharge pas les fichiers déjà ingérés.
-- MAGIC - `PATTERN = '*.csv'` ne prend que les fichiers CSV (protection contre les fichiers parasites dans le dossier).
-- MAGIC
-- MAGIC > Adapter le catalogue et le schéma ci-dessous à votre environnement.

-- COMMAND ----------

USE CATALOG learn_get_started_de_ivanwokfa;
USE SCHEMA get_started_de;

-- COMMAND ----------

-- Table vide : le schéma sera déduit au premier chargement (mergeSchema)
CREATE TABLE IF NOT EXISTS current_employees_bronze;

-- COMMAND ----------

COPY INTO current_employees_bronze
FROM '/Volumes/learn_get_started_de_ivanwokfa/get_started_de/myfiles/'
FILEFORMAT = CSV
PATTERN = '*.csv'
FORMAT_OPTIONS ('header' = 'true', 'inferSchema' = 'true')
COPY_OPTIONS ('mergeSchema' = 'true');

-- COMMAND ----------

-- Vérification : 6 lignes attendues avec les deux fichiers d'exemple
SELECT COUNT(*) AS nb_lignes FROM current_employees_bronze;

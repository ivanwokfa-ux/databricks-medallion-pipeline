-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 03 — Audit et time travel avec Delta Lake
-- MAGIC
-- MAGIC Chaque modification d'une table Delta est enregistrée dans son **journal des transactions**.
-- MAGIC On peut donc savoir qui a fait quoi, lire une ancienne version et revenir en arrière.

-- COMMAND ----------

USE CATALOG learn_get_started_de_ivanwokfa;
USE SCHEMA get_started_de;

-- COMMAND ----------

-- Historique : version, opération, utilisateur, job éventuel
DESCRIBE HISTORY current_employees_bronze;

-- COMMAND ----------

-- Lire la table telle qu'elle était à une version précédente
SELECT * FROM current_employees_bronze VERSION AS OF 1;

-- COMMAND ----------

-- Revenir à une version précédente (à utiliser avec précaution)
-- RESTORE TABLE current_employees_bronze TO VERSION AS OF 1;

-- COMMAND ----------

-- Contrôle qualité simple sur la Silver
SELECT
  COUNT(*)                    AS total_rows,
  COUNT(*) - COUNT(ID)        AS null_ids,
  COUNT(*) - COUNT(FirstName) AS null_names
FROM current_employees_silver;

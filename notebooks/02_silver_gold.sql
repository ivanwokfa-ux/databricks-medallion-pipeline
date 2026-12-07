-- Databricks notebook source
-- MAGIC %md
-- MAGIC # 02 — Silver et Gold : nettoyage puis agrégation
-- MAGIC
-- MAGIC - **Silver** : données nettoyées et enrichies (rôles normalisés en majuscules, horodatage de traitement).
-- MAGIC - **Gold** : agrégat prêt pour le métier (nombre d'employés par rôle).

-- COMMAND ----------

USE CATALOG learn_get_started_de_ivanwokfa;
USE SCHEMA get_started_de;

-- COMMAND ----------

CREATE OR REPLACE TABLE current_employees_silver AS
SELECT
  ID,
  FirstName,
  Country,
  UPPER(Role)         AS Role,
  current_timestamp() AS processed_timestamp
FROM current_employees_bronze;

-- COMMAND ----------

CREATE OR REPLACE TABLE total_roles_gold AS
SELECT
  Role,
  COUNT(*) AS TotalEmployees
FROM current_employees_silver
GROUP BY Role;

-- COMMAND ----------

SELECT * FROM total_roles_gold ORDER BY TotalEmployees DESC, Role;

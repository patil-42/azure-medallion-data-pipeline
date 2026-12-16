# Azure Medallion Data Pipeline: Car Sales

An end-to-end data engineering project that takes raw car sales data through Bronze, Silver and Gold layers on Azure, and models it into a Star Schema ready for analysis.

## Architecture

<img width="1312" height="763" alt="architecture" src="https://github.com/user-attachments/assets/1210a4ab-83ec-4792-ad98-c6e26cb80908" />


## Tech Stack

| Tool | Role |
|---|---|
| Azure Data Factory | Data ingestion and incremental loading |
| Azure SQL Database | Source system |
| Azure Data Lake Storage Gen2 | Storage for all three layers |
| Azure Databricks (PySpark) | Transformation and data modelling |
| Delta Lake | Gold layer tables |
| Unity Catalog | Data governance |

## How It Works

### 1. Source preparation
<img width="1876" height="910" alt="04_adf_Pipeline" src="https://github.com/user-attachments/assets/ac5118ba-388a-4103-a57b-38772557afd6" />

The `source_prep` pipeline pulls the raw data from GitHub over HTTP and loads it into Azure SQL Database.

### 2. Incremental load to Bronze
<img width="1876" height="886" alt="05_adf_Dynamic_pipeline" src="https://github.com/user-attachments/assets/2a912cda-feb6-4bda-9fc7-42d4b575c419" />

The `incremental_load_pipeline` moves only new records into the data lake, stored as Parquet. It uses a **watermark**:

1. Look up where the last load ended.
2. Look up the latest value in the source.
3. Copy only the records in between.
4. Update the watermark with a stored procedure.


Data Factory connects to the three systems through linked services.

### 3. Silver: transformation
A PySpark notebook transforms the Bronze data into one wide table, saved as Parquet.

### 4. Gold: Star Schema
The Silver data is split into one fact table and four dimension tables. Changes to dimensions are handled with **SCD Type 1**, where new values overwrite old ones.

| Table | Contents |
|---|---|
| `factsales` | Revenue, units sold, revenue per unit |
| `dim_branch` | Branch ID and name |
| `dim_dealer` | Dealer ID and name |
| `dim_model` | Model ID and category |
| `dim_date` | Date, day, month, year |

<img width="802" height="525" alt="Dimension_modeling" src="https://github.com/user-attachments/assets/bb52acc3-b8cf-4677-ad98-6fd421bd1c91" />


## Orchestration

A Databricks job named `Data_Model` runs the Silver notebook first, then the four dimensions in parallel, and finally the fact table.

![Job tasks]<img width="1917" height="897" alt="azuredatabricks_1" src="https://github.com/user-attachments/assets/873f99f1-b3ed-4a1d-adff-407038deb073" />


![Successful job run]<img width="1900" height="912" alt="07_adb_jobs   workflow" src="https://github.com/user-attachments/assets/c7e695cd-5d3b-4a9f-951a-ef106e0d3885" />


## Output

The Gold tables can be queried through Unity Catalog (`cars_catalog.gold`).

**Fact table**

![Fact sales]<img width="1901" height="903" alt="azuredatabricks_5" src="https://github.com/user-attachments/assets/6b11d267-c769-4270-884c-ae0055b85197" />


**Dimension tables**

![Dealer dimension]<img width="1907" height="897" alt="azuredatabricks_2" src="https://github.com/user-attachments/assets/62542838-6f5a-4c8d-9442-91ce403b7ba8" />

![Model dimension]<img width="1917" height="888" alt="azuredatabricks_3" src="https://github.com/user-attachments/assets/b5cd3f26-3d85-4151-9239-520bc4fa56f2" />

![Branch dimension]<img width="1917" height="901" alt="azuredatabricks_4" src="https://github.com/user-attachments/assets/f2b749aa-2d9f-4826-8a70-b03eba48a874" />


## Repository Structure

| Folder | Contents |
|---|---|
| `01-architecture` | Architecture and data model diagrams |
| `02-raw-data` | Source datasets |
| `03-sql-scripts` | Azure SQL Database scripts |
| `04-databricks-notebooks` | PySpark notebooks |
| `05-screenshots` | Data Factory and Databricks screenshots |

## What I Learned

- Watermark-based incremental loading
- Medallion architecture
- PySpark transformations
- Star Schema modelling and SCD Type 1
- Job orchestration in Databricks



# Project Architecture

## End-to-End Databricks Analytics Pipeline

```mermaid
flowchart TD
    A["Data Source<br/>Student Mental Health Survey CSV"]
    B["Databricks Managed Volume<br/>Raw Data Storage"]

    A --> B

    subgraph MA["Medallion Architecture"]
        C["Bronze Layer<br/>286 records | 52 columns<br/>Raw Delta Table"]
        D["Silver Layer<br/>286 records | 17 columns<br/>Cleaning and Quality Flags"]
        E["Gold Layer<br/>268 Eligible Students<br/>7 Analytical Views"]

        C -->|Data Quality Assessment| D
        D -->|Eligibility Filtering| E
    end

    B -->|CSV Ingestion| C

    E --> F["AI/BI Dashboard<br/>7 Connected Views<br/>6 Pages | 28 Charts | 9 KPIs"]

    E --> G["Genie AI Analytics<br/>6 Aggregated Views<br/>Natural Language to SQL<br/>6 of 6 Manual Tests Passed"]

    F -.-> H["GitHub Portfolio<br/>SQL Scripts<br/>Dashboard Definition<br/>Technical Documentation"]
    G -.-> H

    style C fill:#CD7F32,stroke:#8B4513,color:#FFFFFF
    style D fill:#C0C0C0,stroke:#808080,color:#222222
    style E fill:#FFD700,stroke:#B8860B,color:#222222
    style F fill:#2563EB,stroke:#1D4ED8,color:#FFFFFF
    style G fill:#059669,stroke:#047857,color:#FFFFFF
```

## Architecture Overview

The project implements a SQL-based Medallion Architecture
in Databricks using Delta Lake tables and analytical views.

- **Bronze:** Preserves the original imported records.
- **Silver:** Applies data cleaning, type conversion,
  categorical standardization and quality flags.
- **Gold:** Provides validated student-level and aggregated
  analytical views.
- **AI/BI Dashboard:** Supports interactive descriptive analytics.
- **Genie:** Enables natural-language analytics using six
  aggregated Gold-layer views.
- **GitHub:** Provides version-controlled implementation
  and technical documentation without distributing raw data.

Solid arrows represent data processing and analytical access.
Dashed arrows represent portfolio documentation and export.

## Data Governance

Raw and transformed individual-level data are excluded from
the public repository. Genie is configured with aggregated
analytical views. Live Databricks resources are subject to
separate access permissions.

## Validation

The pipeline includes data quality assessment, cross-layer
record reconciliation, aggregation checks and numerical
consistency checks.

All six focused manual Genie validation tests passed.
This result is limited to the evaluated questions and does
not establish general AI accuracy.

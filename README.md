# Bike Sales data cleaning and Executive Dashboard

![Dashboard Preview](./Dashboard_Preview.png)

A high-contrast, minimalist Power BI dashboard engineered to track top-line revenue, operational profit margins, and sales velocity. Moving away from standard corporate templates, this project implements a premium, dark-mode industrial aesthetic inspired by modern gallery and application user interfaces—emphasizing stark visual hierarchy, strict typography, and deliberate accent coloring to maximize data scannability.

## 🧹 Data Cleaning & ETL Pipeline

Before building any visuals, the raw bike sales dataset underwent a rigorous data cleaning and transformation pipeline using Power Query (M formula language) to ensure absolute data integrity and modeling accuracy. 

The following optimization steps were executed:

### 1. Missing Values Analysis & Imputation
* **Identification:** Conducted a column-profile check to locate nulls and blanks across key dimensional metrics.
* **Correction:** Handled missing values by applying logical imputation rules (e.g., filling missing customer data using surrogate mapping) and removing corrupted rows where critical financial transactional data was non-recoverable.

### 2. Standardizing Spelling Inconsistencies
* **The Problem:** The raw data contained redundant entries due to human data-entry errors, typos, and variations in product naming conventions (e.g., identical categories written with different capitalization or spacing).
* **The Fix:** Applied text-transformation functions (`Text.Trim`, `Text.Lower`) and conditional replacement logic to merge disparate text strings into clean, standardized categories—preventing fragmented aggregations in the charts.

### 3. Duplicate Record Elimination
* **The Problem:** Redundant row data threatened to artificially inflate the `Total Revenue` and `Units Sold` metrics.
* **The Fix:** Isolated unique transactional footprints across composite keys and stripped out duplicate rows, ensuring each sale is represented exactly once in the data model.

### 4. Schema Engineering: Addition of a Surrogate Key
* **The Fix:** Generated a unique, sequential **Surrogate Key** integer column (`Sales_Key`) at the fact-table level. 
* **Objective:** This decouples the data model from volatile natural business keys, ensures optimized indexing, and establishes a bulletproof primary key to facilitate seamless relationships within the Power BI star schema.

## 📊 Dashboard Visual Architecture

The visual layout is organized into an intuitive executive-summary framework, ensuring core operational health metrics are processed within the first three seconds of viewing:

* **Top Row (The Pulse):** Features primary high-visibility KPI cards tracking **Total Revenue**, **Total Profit**, and **Profit Margin (%)**. These are positioned horizontally alongside a global, continuous **Temporal Slicer (Date Range)** for real-time dashboard interaction.
* **Lower Left (The Velocity):** A continuous **Time-Series Line Chart** tracking revenue trends over dates to highlight operational velocity, cyclical demand patterns, and seasonality spikes.
* **Lower Right (The Territory):** A clean, horizontal **Clustered Bar Chart** tracking regional revenue performance, ensuring geographic performance is immediately clear without vertical text strain.

---

## 🛠️ Data Engineering & Modeling

The underlying dataset was processed and modeled within Power BI to ensure optimized execution times and accurate aggregation across dynamic date horizons. 

### Core DAX Measures Developed
To ensure absolute calculation integrity when filtering across varying temporal segments, dedicated DAX measures were implemented rather than relying on raw column implicit aggregates:

1.  **Total Revenue**
    ```dax
    Total Revenue = SUM('public cleaned_sales'[sum_of_revenue])
    ```
    *Objective:* Establishes the core top-line gross intake metric across historical datasets.

2.  **Profit Margin (%)**
    ```dax
    Profit Margin = 
    DIVIDE(
        [Total Revenue] - SUM('public cleaned_sales'[sum_of_cost]), 
        [Total Revenue], 
        0
    )
    ```
    *Objective:* Leverages the BLANK-safe `DIVIDE` function to mitigate split-by-zero structural calculations during empty filtering states, providing an exact net margin indicator.

---

## 🎨 UI/UX Design System Specification

Adhering to strict, high-contrast visual design principles, the report overrides the default Power BI look-and-feel with a tailor-made industrial aesthetic:

* **Canvas Background:** Dark Matte Charcoal (`#242424`) providing a low-fatigue, premium backdrop.
* **Primary Type & Callouts:** Crisp White (`#FFFFFF`) at high bold weights for immediate readability of critical metrics.
* **Muted Labels:** Neutral Mid-Grey (`#7A7A7A`) for secondary category metrics and axes titles, ensuring they do not compete with critical data layers.
* **Accent Indicator:** Burnt Amber / Dark Orange (`#E05326`) applied surgically to trend lines and highlight parameters to direct the end-user's focus to primary performance pathways.
* **Card Frameworks:** Container backgrounds are stripped entirely (`0% Transparency Fill`) or explicitly matched to the canvas color, framed by ultra-thin, low-contrast component borders (`#333333`) to replicate clean grid dividers.

---

## 📈 Key Insights & Analytical Value
* **Dynamic Synchronization:** Testing across specific dates demonstrates instantaneous data-model recalculations, maintaining fluid cross-filtering across geographic, financial, and temporal elements simultaneously.
* **Volume vs. Value Nuance:** The design isolates structural high-ticket categories from volume metrics, safeguarding the dashboard from misleading skewing typical in multi-tier retail distribution datasets.

import argparse
import logging
from pathlib import Path
import duckdb

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
)
logger = logging.getLogger(__name__)


# SECTION 1: Config (table_name -> (csv_filename, required_columns))
TABLES = {
    "beneficiary_summary_2008": (
        "DE1_0_2008_Beneficiary_Summary_File_Sample_1.csv",
        {"DESYNPUF_ID", "BENE_BIRTH_DT", "SP_STATE_CODE"},
    ),
    "inpatient_claims": (
        "DE1_0_2008_to_2010_Inpatient_Claims_Sample_1.csv",
        {"DESYNPUF_ID", "CLM_ID", "SEGMENT"},
    ),
    "beneficiary_summary_2009": (
        "DE1_0_2009_Beneficiary_Summary_File_Sample_1.csv",
        {"DESYNPUF_ID", "BENE_BIRTH_DT", "SP_STATE_CODE"},
    ),
    "beneficiary_summary_2010": (
        "DE1_0_2010_Beneficiary_Summary_File_Sample_1.csv",
        {"DESYNPUF_ID", "BENE_BIRTH_DT", "SP_STATE_CODE"},
    )
}

# SECTION 2: Worker function (handles ONE table)
# Paste the load_single_table(...) function from my previous message right here!
from pathlib import Path
import duckdb

def load_single_table(
    con: duckdb.DuckDBPyConnection,
    table_name: str,
    csv_path: Path,
    bronze_dir: Path,
    required_columns: set[str],
) -> int:
    if not csv_path.exists():
        raise FileNotFoundError(f"Missing raw CSV: {csv_path}")

    # 1. Fail fast if required columns are missing (reads header only)
    cols = {
        row[0].upper()
        for row in con.execute(
            f"DESCRIBE SELECT * FROM read_csv('{csv_path}', header=true, all_varchar=true)"
        ).fetchall()
    }
    missing = required_columns - cols
    if missing:
        raise ValueError(f"{csv_path.name} is missing required columns: {sorted(missing)}")

    # 2. Write Parquet Bronze file
    bronze_dir.mkdir(parents=True, exist_ok=True)
    parquet_path = bronze_dir / f"{table_name}.parquet"
    con.execute(f"""
        COPY (SELECT * FROM read_csv('{csv_path}', header=true, all_varchar=true))
        TO '{parquet_path}' (FORMAT PARQUET)
    """)

    # 3. Load DuckDB raw table from Parquet
    con.execute(f"""
        CREATE OR REPLACE TABLE raw.{table_name} AS
        SELECT * FROM read_parquet('{parquet_path}')
    """)
    return con.execute(f"SELECT COUNT(*) FROM raw.{table_name}").fetchone()[0]

# SECTION 3: Loop function (calls the worker once per table)
def load_all(raw_dir: Path, bronze_dir: Path, db_path: Path) -> dict[str, int]:
    row_counts = {}
    with duckdb.connect(str(db_path)) as con:
        con.execute("CREATE SCHEMA IF NOT EXISTS raw")

        for table_name, (filename, required_cols) in TABLES.items():
            csv_path = raw_dir / filename
            count = load_single_table(con, table_name, csv_path, bronze_dir, required_cols)
            row_counts[table_name] = count
            logger.info("Loaded %s rows into raw.%s", f"{count:,}", table_name)

    return row_counts


# SECTION 4: CLI Entrypoint (only runs when executed from terminal, NOT when imported by pytest!)
def main() -> None:
    parser = argparse.ArgumentParser(description="Load raw CMS CSVs into Parquet and DuckDB.")
    parser.add_argument("--raw-dir", default="claims_analytics/data/raw")
    parser.add_argument("--bronze-dir", default="claims_analytics/data/bronze")
    parser.add_argument("--db-path", default="claims_analytics/dev.duckdb")
    args = parser.parse_args()

    load_all(Path(args.raw_dir), Path(args.bronze_dir), Path(args.db_path))


if __name__ == "__main__":
    main()
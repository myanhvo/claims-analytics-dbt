from pathlib import Path
import duckdb
import pytest

from scripts.load_raw import load_single_table


def test_load_single_table_happy_path(tmp_path: Path):
    # 1. Arrange: create a tiny 2-row fake CSV in the temp folder
    csv_path = tmp_path / "sample.csv"
    csv_path.write_text(
        "DESYNPUF_ID,CLM_ID,SEGMENT\n"
        "BENE001,CLM001,1\n"
        "BENE002,CLM002,1\n"
    )
    bronze_dir = tmp_path / "bronze"
    db_path = tmp_path / "test.duckdb"

    # 2. Act: run your function
    with duckdb.connect(str(db_path)) as con:
        con.execute("CREATE SCHEMA raw")
        count = load_single_table(
            con=con,
            table_name="inpatient_claims",
            csv_path=csv_path,
            bronze_dir=bronze_dir,
            required_columns={"DESYNPUF_ID", "CLM_ID", "SEGMENT"},
        )

    # 3. Assert: verify row count AND Parquet file creation
    assert count == 2
    assert (bronze_dir / "inpatient_claims.parquet").exists()


def test_load_single_table_missing_file(tmp_path: Path):
    csv_path = tmp_path / "does_not_exist.csv"
    bronze_dir = tmp_path / "bronze"
    db_path = tmp_path / "test.duckdb"

    with duckdb.connect(str(db_path)) as con:
        con.execute("CREATE SCHEMA raw")
        with pytest.raises(FileNotFoundError):
            load_single_table(
                con=con,
                table_name="inpatient_claims",
                csv_path=csv_path,
                bronze_dir=bronze_dir,
                required_columns={"DESYNPUF_ID", "CLM_ID", "SEGMENT"},
            )


def test_load_single_table_missing_required_column(tmp_path: Path):
    csv_path = tmp_path / "missing_column.csv"
    csv_path.write_text(
        "DESYNPUF_ID,CLM_ID\n"
        "BENE001,CLM001\n"
        "BENE002,CLM002\n"
    )

    bronze_dir = tmp_path / "bronze"
    db_path = tmp_path / "test.duckdb"

    with duckdb.connect(str(db_path)) as con:
        con.execute("CREATE SCHEMA raw")
        with pytest.raises(ValueError):
            load_single_table(
                con=con,
                table_name="inpatient_claims",
                csv_path=csv_path,
                bronze_dir=bronze_dir,
                required_columns={"DESYNPUF_ID", "CLM_ID", "SEGMENT"},
            )

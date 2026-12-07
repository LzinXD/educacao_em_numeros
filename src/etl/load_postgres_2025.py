"""Carga e validação do Data Warehouse PostgreSQL (piloto Censo Escolar 2025 - MA).

Executa os scripts DDL em `sql/`, carrega os CSVs processados de
`data/processed/inep/2025/` para o schema `staging` via COPY e executa a
transformação `staging -> dw`, validando contagens e integridade referencial.
"""

from __future__ import annotations

import json
import os
from pathlib import Path

import psycopg
from dotenv import load_dotenv

PROJECT_ROOT = Path(__file__).resolve().parents[2]
SQL_DIR = PROJECT_ROOT / "sql"
PROCESSED_DIR = PROJECT_ROOT / "data" / "processed" / "inep" / "2025"

DDL_SCRIPTS = (
    "01_create_schemas.sql",
    "02_create_staging.sql",
    "03_create_dw.sql",
    "04_create_indexes.sql",
)

STAGING_LOADS = (
    ("staging.escolas_ma_2025", "escolas_ma_2025.csv"),
    ("staging.matriculas_ma_2025", "matriculas_ma_2025.csv"),
    ("staging.docentes_ma_2025", "docentes_ma_2025.csv"),
)


def get_connection() -> psycopg.Connection:
    """Abre conexão com o PostgreSQL usando variáveis de ambiente do `.env`."""
    load_dotenv(PROJECT_ROOT / ".env")
    required = ("PGHOST", "PGDATABASE", "PGUSER", "PGPASSWORD")
    missing = [var for var in required if not os.environ.get(var)]
    if missing:
        raise RuntimeError(
            f"Variáveis de ambiente ausentes no .env: {', '.join(missing)}"
        )

    return psycopg.connect(
        host=os.environ["PGHOST"],
        port=os.environ.get("PGPORT", "5432"),
        dbname=os.environ["PGDATABASE"],
        user=os.environ["PGUSER"],
        password=os.environ["PGPASSWORD"],
    )


def execute_sql_file(cur: psycopg.Cursor, sql_path: Path) -> None:
    """Executa um arquivo SQL completo no cursor informado."""
    sql_text = sql_path.read_text(encoding="utf-8")
    cur.execute(sql_text)


def load_csv_to_staging(cur: psycopg.Cursor, table_name: str, csv_path: Path) -> None:
    """Carrega um CSV UTF-8 delimitado por `;` via COPY preservando vazios como NULL."""
    if not csv_path.exists():
        raise FileNotFoundError(f"Arquivo processado não encontrado: {csv_path}")

    copy_sql = (
        f"COPY {table_name} FROM STDIN "
        "WITH (FORMAT csv, HEADER true, DELIMITER ';', NULL '', ENCODING 'UTF8')"
    )
    with csv_path.open("rb") as f, cur.copy(copy_sql) as copy:
        while chunk := f.read(65536):
            copy.write(chunk)


def validate_load(cur: psycopg.Cursor) -> dict[str, int]:
    """Valida contagens e regras de integridade comparando com `etl_manifest.json`."""
    manifest = json.loads(
        (PROCESSED_DIR / "etl_manifest.json").read_text(encoding="utf-8")
    )
    expected_schools = manifest["tables"]["escola"]["rows_ma"]
    expected_mat = manifest["tables"]["matricula"]["rows_ma"]
    expected_doc = manifest["tables"]["docente"]["rows_ma"]
    expected_mun = manifest["tables"]["escola"]["municipalities_ma"]
    expected_missing_infra = manifest["tables"]["escola"][
        "rows_with_any_missing_infrastructure"
    ]

    counts: dict[str, int] = {}
    tables_to_count = (
        "staging.escolas_ma_2025",
        "staging.matriculas_ma_2025",
        "staging.docentes_ma_2025",
        "dw.dim_tempo",
        "dw.dim_municipio",
        "dw.dim_rede_ensino",
        "dw.dim_escola",
        "dw.fato_infraestrutura",
        "dw.fato_matriculas",
        "dw.fato_docentes",
    )
    for tbl in tables_to_count:
        cur.execute(f"SELECT COUNT(*) FROM {tbl}")
        counts[tbl] = cur.fetchone()[0]

    assert counts["staging.escolas_ma_2025"] == expected_schools
    assert counts["staging.matriculas_ma_2025"] == expected_mat
    assert counts["staging.docentes_ma_2025"] == expected_doc
    assert counts["dw.dim_tempo"] == 1
    assert counts["dw.dim_municipio"] == expected_mun
    assert counts["dw.dim_rede_ensino"] == 4
    assert counts["dw.dim_escola"] == expected_schools
    assert counts["dw.fato_infraestrutura"] == expected_schools
    assert counts["dw.fato_matriculas"] == expected_mat
    assert counts["dw.fato_docentes"] == expected_doc

    # Verifica preservação de NULLs na infraestrutura (paralisadas/extintas)
    cur.execute(
        "SELECT COUNT(*) FROM dw.fato_infraestrutura WHERE in_internet IS NULL"
    )
    null_infra = cur.fetchone()[0]
    assert null_infra == expected_missing_infra, (
        f"Esperado {expected_missing_infra} nulos em in_internet, obtido {null_infra}"
    )

    # Verifica que escolas em atividade não possuem NULL em in_internet
    cur.execute(
        """
        SELECT COUNT(*)
        FROM dw.fato_infraestrutura
        WHERE tp_situacao_funcionamento = 1 AND in_internet IS NULL
        """
    )
    active_null_infra = cur.fetchone()[0]
    assert active_null_infra == 0, (
        f"Escolas em atividade com in_internet NULL: {active_null_infra}"
    )

    counts["dw.fato_infraestrutura_null_internet"] = null_infra
    return counts


def main() -> None:
    """Executa DDL, carga de staging, carga de dw e validações pós-carga."""
    with get_connection() as conn:
        with conn.cursor() as cur:
            for script in DDL_SCRIPTS:
                execute_sql_file(cur, SQL_DIR / script)

            staging_tables = ", ".join(tbl for tbl, _ in STAGING_LOADS)
            cur.execute(f"TRUNCATE TABLE {staging_tables}")

            for table_name, filename in STAGING_LOADS:
                load_csv_to_staging(cur, table_name, PROCESSED_DIR / filename)

            execute_sql_file(cur, SQL_DIR / "05_load_dw_2025.sql")
            counts = validate_load(cur)

        conn.commit()

    print("Carga e validação concluídas com sucesso:")
    for key, value in counts.items():
        print(f"  {key}: {value}")


if __name__ == "__main__":
    main()

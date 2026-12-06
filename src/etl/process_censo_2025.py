"""ETL inicial do Censo Escolar 2025 para o recorte do Maranhão.

Os arquivos originais permanecem em data/raw/. Escola, matrícula e docente
são exportadas separadamente para preservar a ausência de registros em uma
tabela sem converter essa ausência em zero.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import pandas as pd


PROJECT_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_INPUT_DIR = (
    PROJECT_ROOT / "data" / "raw" / "inep" / "microdados_censo_escolar_2025_v2" / "dados"
)
DEFAULT_OUTPUT_DIR = PROJECT_ROOT / "data" / "processed" / "inep" / "2025"
CSV_SEPARATOR = ";"
CSV_ENCODING = "cp1252"
STATE_ABBREVIATION = "MA"
STATE_CODE = "21"
REFERENCE_YEAR = "2025"

COMMON_COLUMNS = [
    "NU_ANO_CENSO",
    "SG_UF",
    "CO_UF",
    "CO_MUNICIPIO",
    "NO_MUNICIPIO",
    "CO_ENTIDADE",
]

SCHOOL_INFRASTRUCTURE_COLUMNS = [
    "IN_INTERNET",
    "IN_BIBLIOTECA_SALA_LEITURA",
    "IN_LABORATORIO_INFORMATICA",
    "IN_AGUA_POTAVEL",
    "IN_AGUA_REDE_PUBLICA",
    "IN_AGUA_POCO_ARTESIANO",
    "IN_AGUA_CACIMBA",
    "IN_AGUA_FONTE_RIO",
    "IN_AGUA_INEXISTENTE",
    "IN_AGUA_CARRO_PIPA",
    "IN_ENERGIA_REDE_PUBLICA",
    "IN_ENERGIA_GERADOR_FOSSIL",
    "IN_ENERGIA_RENOVAVEL",
    "IN_ENERGIA_INEXISTENTE",
    "IN_ESGOTO_REDE_PUBLICA",
    "IN_ESGOTO_FOSSA_SEPTICA",
    "IN_ESGOTO_FOSSA_COMUM",
    "IN_ESGOTO_INEXISTENTE",
]

SCHOOL_CATEGORICAL_COLUMNS = [
    "CO_REDE",
    "TP_DEPENDENCIA",
    "TP_LOCALIZACAO",
    "TP_SITUACAO_FUNCIONAMENTO",
]

MATRICULA_COLUMNS = [
    "QT_MAT_BAS",
    "QT_MAT_INF",
    "QT_MAT_FUND",
    "QT_MAT_MED",
    "QT_MAT_PROF",
    "QT_MAT_EJA",
    "QT_MAT_ESP",
]

DOCENTE_COLUMNS = ["QT_DOC_BAS"]

TABLE_SPECS = {
    "escola": {
        "source": "Tabela_Escola_2025_V2.csv",
        "output": "escolas_ma_2025.csv",
        "columns": COMMON_COLUMNS
        + SCHOOL_CATEGORICAL_COLUMNS
        + SCHOOL_INFRASTRUCTURE_COLUMNS,
        "integer_columns": ["NU_ANO_CENSO"]
        + SCHOOL_CATEGORICAL_COLUMNS
        + SCHOOL_INFRASTRUCTURE_COLUMNS,
    },
    "matricula": {
        "source": "Tabela_Matricula_2025_V2.csv",
        "output": "matriculas_ma_2025.csv",
        "columns": COMMON_COLUMNS + MATRICULA_COLUMNS,
        "integer_columns": ["NU_ANO_CENSO"] + MATRICULA_COLUMNS,
    },
    "docente": {
        "source": "Tabela_Docente_2025_V2.csv",
        "output": "docentes_ma_2025.csv",
        "columns": COMMON_COLUMNS + DOCENTE_COLUMNS,
        "integer_columns": ["NU_ANO_CENSO"] + DOCENTE_COLUMNS,
    },
}

IDENTIFIER_COLUMNS = ["CO_UF", "CO_MUNICIPIO", "CO_ENTIDADE"]
ALLOWED_CATEGORIES = {
    "CO_REDE": {1, 2},
    "TP_DEPENDENCIA": {1, 2, 3, 4},
    "TP_LOCALIZACAO": {1, 2},
    "TP_SITUACAO_FUNCIONAMENTO": {1, 2, 3, 4},
}


def read_source_table(input_dir: Path, table_name: str) -> tuple[pd.DataFrame, int]:
    """Read selected columns as text so blank values and codes are preserved."""
    spec = TABLE_SPECS[table_name]
    source_path = input_dir / spec["source"]
    if not source_path.is_file():
        raise FileNotFoundError(f"Arquivo do INEP não encontrado: {source_path}")

    frame = pd.read_csv(
        source_path,
        sep=CSV_SEPARATOR,
        encoding=CSV_ENCODING,
        usecols=spec["columns"],
        dtype="string",
        keep_default_na=False,
        low_memory=False,
    )
    return frame, len(frame)


def display_path(path: Path) -> str:
    """Use a project-relative path in the manifest when possible."""
    resolved = path.resolve()
    try:
        return resolved.relative_to(PROJECT_ROOT).as_posix()
    except ValueError:
        return str(resolved)


def verify_source_md5(input_dir: Path, table_names: list[str]) -> dict[str, str]:
    """Verify each ETL input against the MD5 manifest distributed by INEP."""
    manifest_path = input_dir / "md5_microdados_ed_basica_2025.txt"
    if not manifest_path.is_file():
        raise FileNotFoundError(f"Manifesto MD5 do INEP não encontrado: {manifest_path}")

    expected_hashes = {}
    for line in manifest_path.read_text(encoding="utf-8-sig").splitlines():
        if "*" not in line:
            continue
        expected, filename = line.split("*", maxsplit=1)
        expected_hashes[filename.strip().lower()] = expected.strip().upper()

    verified = {}
    for table_name in table_names:
        filename = TABLE_SPECS[table_name]["source"]
        expected = expected_hashes.get(filename.lower())
        if expected is None:
            raise ValueError(f"Hash MD5 não consta no manifesto do INEP: {filename}")

        source_path = input_dir / filename
        digest = hashlib.md5(usedforsecurity=False)
        with source_path.open("rb") as source_file:
            for chunk in iter(lambda: source_file.read(1024 * 1024), b""):
                digest.update(chunk)
        actual = digest.hexdigest().upper()
        if actual != expected:
            raise ValueError(f"Hash MD5 divergente no arquivo original: {filename}")
        verified[filename] = actual

    return verified


def filter_to_ma(frame: pd.DataFrame, table_name: str) -> tuple[pd.DataFrame, dict[str, int]]:
    """Keep Maranhão rows and validate the state and municipality identifiers."""
    if "SG_UF" not in frame or "CO_UF" not in frame:
        raise ValueError(f"{table_name}: colunas SG_UF e CO_UF são necessárias ao filtro.")

    blank_state_labels = int(frame["SG_UF"].eq("").sum())
    in_state = frame["SG_UF"].eq(STATE_ABBREVIATION)
    selected = frame.loc[in_state].copy()

    if selected.empty:
        raise ValueError(f"{table_name}: o filtro do Maranhão não retornou linhas.")
    if not selected["CO_UF"].eq(STATE_CODE).all():
        raise ValueError(f"{table_name}: SG_UF = MA não corresponde exclusivamente a CO_UF = 21.")
    if not selected["NU_ANO_CENSO"].eq(REFERENCE_YEAR).all():
        raise ValueError(f"{table_name}: foram encontrados anos diferentes de {REFERENCE_YEAR}.")

    for column in IDENTIFIER_COLUMNS:
        if selected[column].eq("").any():
            raise ValueError(f"{table_name}: identificador vazio encontrado em {column} no Maranhão.")

    if selected["NO_MUNICIPIO"].eq("").any():
        raise ValueError(f"{table_name}: nome do município vazio no recorte do Maranhão.")
    if not selected["CO_MUNICIPIO"].str.len().eq(7).all():
        raise ValueError(f"{table_name}: CO_MUNICIPIO deve manter sete dígitos no Maranhão.")
    if not selected["CO_ENTIDADE"].str.len().eq(8).all():
        raise ValueError(f"{table_name}: CO_ENTIDADE deve manter oito dígitos no Maranhão.")

    return selected, {
        "source_rows": len(frame),
        "rows_ma": len(selected),
        "rows_excluded_outside_ma": len(frame) - len(selected),
        "rows_blank_sg_uf_in_source": blank_state_labels,
        "municipalities_ma": int(selected["CO_MUNICIPIO"].nunique()),
        "schools_ma": int(selected["CO_ENTIDADE"].nunique()),
    }


def convert_integer_columns(
    frame: pd.DataFrame, columns: list[str], table_name: str
) -> pd.DataFrame:
    """Convert documented numeric columns to nullable integers without filling blanks."""
    converted = frame.copy()
    for column in columns:
        raw = converted[column].mask(converted[column].eq(""), pd.NA)
        numeric = pd.to_numeric(raw, errors="coerce")
        invalid = raw.notna() & numeric.isna()
        if invalid.any():
            examples = raw.loc[invalid].unique().tolist()[:5]
            raise ValueError(f"{table_name}: valores não numéricos em {column}: {examples}")
        fractional = numeric.dropna().mod(1).ne(0)
        if fractional.any():
            raise ValueError(f"{table_name}: valores não inteiros em {column}.")
        if numeric.dropna().lt(0).any():
            raise ValueError(f"{table_name}: valor negativo em {column}.")
        converted[column] = numeric.astype("Int64")
    return converted


def validate_school_frame(frame: pd.DataFrame) -> dict[str, Any]:
    """Validate key uniqueness and documented categories for school-level data."""
    if frame["CO_ENTIDADE"].duplicated().any():
        raise ValueError("escola: CO_ENTIDADE deve identificar uma linha por escola.")

    missing_categories = [
        column for column in SCHOOL_CATEGORICAL_COLUMNS if frame[column].isna().any()
    ]
    if missing_categories:
        raise ValueError(f"escola: categorias ausentes em {missing_categories}.")

    for column, allowed in ALLOWED_CATEGORIES.items():
        observed = set(frame[column].dropna().astype(int).unique())
        invalid = observed - allowed
        if invalid:
            raise ValueError(f"escola: categorias inesperadas em {column}: {sorted(invalid)}")

    expected_network = frame["TP_DEPENDENCIA"].map({1: 1, 2: 1, 3: 1, 4: 2}).astype("Int64")
    mismatch = frame["CO_REDE"].ne(expected_network)
    if mismatch.any():
        raise ValueError("escola: CO_REDE diverge da derivação documentada de TP_DEPENDENCIA.")

    for column in SCHOOL_INFRASTRUCTURE_COLUMNS:
        observed = set(frame[column].dropna().astype(int).unique())
        if observed - {0, 1}:
            raise ValueError(f"escola: categoria inesperada no indicador {column}.")

    active = frame["TP_SITUACAO_FUNCIONAMENTO"].eq(1)
    missing_infrastructure = frame[SCHOOL_INFRASTRUCTURE_COLUMNS].isna().any(axis=1)
    if (active & missing_infrastructure).any():
        raise ValueError("escola: infraestrutura ausente encontrada em escola em atividade.")

    status_counts = {
        str(status): int(count)
        for status, count in frame["TP_SITUACAO_FUNCIONAMENTO"].value_counts(dropna=False).items()
    }
    return {
        "duplicate_CO_ENTIDADE": 0,
        "school_status_counts": status_counts,
        "rows_with_any_missing_infrastructure": int(missing_infrastructure.sum()),
    }


def validate_fact_frame(frame: pd.DataFrame, table_name: str) -> dict[str, int]:
    """Validate a school-aggregated table without imputing missing measures."""
    if frame["CO_ENTIDADE"].duplicated().any():
        raise ValueError(f"{table_name}: CO_ENTIDADE duplicado na tabela agregada por escola.")

    measure_columns = MATRICULA_COLUMNS if table_name == "matricula" else DOCENTE_COLUMNS
    for column in measure_columns:
        values = frame[column]
        if values.dropna().lt(0).any():
            raise ValueError(f"{table_name}: valor negativo em {column}.")

    return {
        "duplicate_CO_ENTIDADE": 0,
        "rows_with_missing_measures": int(frame[measure_columns].isna().any(axis=1).sum()),
    }


def prepare_table(input_dir: Path, table_name: str) -> tuple[pd.DataFrame, dict[str, Any]]:
    """Load, filter, convert and validate one source table."""
    source_frame, source_rows = read_source_table(input_dir, table_name)
    filtered, filter_summary = filter_to_ma(source_frame, table_name)
    integer_columns = TABLE_SPECS[table_name]["integer_columns"]
    processed = convert_integer_columns(filtered, integer_columns, table_name)

    if table_name == "escola":
        validation_summary = validate_school_frame(processed)
    else:
        validation_summary = validate_fact_frame(processed, table_name)

    summary = {**filter_summary, **validation_summary}
    if summary["source_rows"] != source_rows:
        raise AssertionError(f"{table_name}: contagem de origem inesperada.")
    return processed, summary


def build_outputs(
    input_dir: Path = DEFAULT_INPUT_DIR,
    output_dir: Path = DEFAULT_OUTPUT_DIR,
) -> tuple[dict[str, pd.DataFrame], dict[str, dict[str, Any]]]:
    """Prepare the three selected tables and validate their school-key relationships."""
    source_hashes = verify_source_md5(input_dir, list(TABLE_SPECS))
    frames: dict[str, pd.DataFrame] = {}
    summaries: dict[str, dict[str, Any]] = {}

    for table_name in TABLE_SPECS:
        frames[table_name], summaries[table_name] = prepare_table(input_dir, table_name)

    school_keys = set(frames["escola"]["CO_ENTIDADE"])
    for table_name in ("matricula", "docente"):
        unknown_keys = set(frames[table_name]["CO_ENTIDADE"]) - school_keys
        if unknown_keys:
            raise ValueError(f"{table_name}: escolas sem correspondência na tabela escola.")

    active_school_keys = set(
        frames["escola"].loc[
            frames["escola"]["TP_SITUACAO_FUNCIONAMENTO"].eq(1), "CO_ENTIDADE"
        ]
    )
    for table_name in ("matricula", "docente"):
        missing_rows = active_school_keys - set(frames[table_name]["CO_ENTIDADE"])
        summaries["escola"][f"active_MA_schools_without_{table_name}_row"] = len(missing_rows)

    summary = {
        "reference_year": int(REFERENCE_YEAR),
        "state": STATE_ABBREVIATION,
        "state_code": STATE_CODE,
        "source_encoding": CSV_ENCODING,
        "source_separator": CSV_SEPARATOR,
        "source_directory": display_path(input_dir),
        "output_directory": display_path(output_dir),
        "verified_source_md5": source_hashes,
        "missing_values_policy": "Preserve as null; do not replace absent rows or blanks with zero.",
        "tables": summaries,
    }
    return frames, summary


def write_outputs(
    frames: dict[str, pd.DataFrame],
    summary: dict[str, Any],
    output_dir: Path,
    overwrite: bool = False,
) -> list[Path]:
    """Write processed CSVs and a manifest; refuse to overwrite unless requested."""
    check_output_policy(output_dir, overwrite)
    output_dir.mkdir(parents=True, exist_ok=True)

    temporary_paths: list[Path] = []
    final_paths: list[Path] = []
    try:
        for table_name, spec in TABLE_SPECS.items():
            destination = output_dir / spec["output"]
            temporary = destination.with_suffix(destination.suffix + ".tmp")
            frames[table_name].to_csv(
                temporary,
                sep=CSV_SEPARATOR,
                encoding="utf-8",
                index=False,
                na_rep="",
            )
            temporary_paths.append(temporary)
            final_paths.append(destination)

        completed_summary = {
            **summary,
            "generated_at_utc": datetime.now(timezone.utc).isoformat(),
            "outputs": [
                {
                    "file": path.name,
                    "rows": len(frames[table_name]),
                    "columns": list(frames[table_name].columns),
                }
                for table_name, path in zip(TABLE_SPECS, final_paths)
            ],
        }
        manifest_path = output_dir / "etl_manifest.json"
        manifest_temporary = manifest_path.with_suffix(".json.tmp")
        manifest_temporary.write_text(
            json.dumps(completed_summary, ensure_ascii=False, indent=2),
            encoding="utf-8",
        )
        temporary_paths.append(manifest_temporary)
        final_paths.append(manifest_path)

        for temporary, destination in zip(temporary_paths, final_paths):
            os.replace(temporary, destination)
    finally:
        for temporary in temporary_paths:
            temporary.unlink(missing_ok=True)

    return final_paths


def check_output_policy(output_dir: Path, overwrite: bool = False) -> None:
    """Prevent accidental replacement of processed files unless explicitly allowed."""
    expected_paths = [output_dir / spec["output"] for spec in TABLE_SPECS.values()]
    manifest_path = output_dir / "etl_manifest.json"
    existing = [path for path in [*expected_paths, manifest_path] if path.exists()]
    if existing and not overwrite:
        names = ", ".join(path.name for path in existing)
        raise FileExistsError(f"Saídas já existem ({names}); use --overwrite para substituí-las.")


def run_etl(
    input_dir: Path = DEFAULT_INPUT_DIR,
    output_dir: Path = DEFAULT_OUTPUT_DIR,
    overwrite: bool = False,
) -> dict[str, Any]:
    """Run the initial ETL and return the validated manifest."""
    check_output_policy(output_dir, overwrite)
    frames, summary = build_outputs(input_dir=input_dir, output_dir=output_dir)
    written = write_outputs(frames, summary, output_dir, overwrite=overwrite)
    return {**summary, "outputs": [str(path) for path in written]}


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--input-dir",
        type=Path,
        default=DEFAULT_INPUT_DIR,
        help="Pasta com os CSVs brutos do Censo Escolar 2025.",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=DEFAULT_OUTPUT_DIR,
        help="Destino dos CSVs tratados e do manifesto de validação.",
    )
    parser.add_argument(
        "--overwrite",
        action="store_true",
        help="Permite substituir saídas anteriores deste ETL.",
    )
    args = parser.parse_args()
    result = run_etl(args.input_dir, args.output_dir, overwrite=args.overwrite)
    print(json.dumps(result, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()

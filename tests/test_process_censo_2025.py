import hashlib
import tempfile
import unittest
from pathlib import Path

import pandas as pd

from src.etl.process_censo_2025 import (
    SCHOOL_CATEGORICAL_COLUMNS,
    SCHOOL_INFRASTRUCTURE_COLUMNS,
    convert_integer_columns,
    check_output_policy,
    filter_to_ma,
    validate_fact_frame,
    validate_school_frame,
    verify_source_md5,
)


class FilterToMaranhaoTests(unittest.TestCase):
    def setUp(self):
        self.source = pd.DataFrame(
            {
                "NU_ANO_CENSO": ["2025", "2025", "2025"],
                "SG_UF": ["MA", "RS", ""],
                "CO_UF": ["21", "43", "43"],
                "CO_MUNICIPIO": ["2100055", "4319901", "4319901"],
                "NO_MUNICIPIO": ["Imperatriz", "Tramandai", ""],
                "CO_ENTIDADE": ["21000001", "43145832", "43145833"],
            }
        )

    def test_filters_mar_from_other_states_and_blank_state_labels(self):
        selected, summary = filter_to_ma(self.source, "escola")

        self.assertEqual(selected["CO_ENTIDADE"].tolist(), ["21000001"])
        self.assertEqual(selected["CO_UF"].unique().tolist(), ["21"])
        self.assertEqual(summary["source_rows"], 3)
        self.assertEqual(summary["rows_ma"], 1)
        self.assertEqual(summary["rows_blank_sg_uf_in_source"], 1)

    def test_rejects_ma_rows_with_inconsistent_state_code(self):
        invalid = self.source.iloc[[0]].copy()
        invalid.loc[:, "CO_UF"] = "43"

        with self.assertRaisesRegex(ValueError, "CO_UF = 21"):
            filter_to_ma(invalid, "escola")


class NullableIntegerTests(unittest.TestCase):
    def test_blank_is_preserved_as_missing_not_zero(self):
        source = pd.DataFrame({"QT_MAT_BAS": ["", "0", "12"]})

        converted = convert_integer_columns(source, ["QT_MAT_BAS"], "matricula")

        self.assertTrue(pd.isna(converted.loc[0, "QT_MAT_BAS"]))
        self.assertEqual(int(converted.loc[1, "QT_MAT_BAS"]), 0)
        self.assertEqual(int(converted.loc[2, "QT_MAT_BAS"]), 12)
        self.assertEqual(str(converted["QT_MAT_BAS"].dtype), "Int64")

    def test_rejects_non_numeric_measure(self):
        source = pd.DataFrame({"QT_MAT_BAS": ["12", "indefinido"]})

        with self.assertRaisesRegex(ValueError, "não numéricos"):
            convert_integer_columns(source, ["QT_MAT_BAS"], "matricula")


class SourceChecksumTests(unittest.TestCase):
    def test_accepts_source_file_matching_inep_manifest(self):
        source_name = "Tabela_Escola_2025_V2.csv"
        contents = b"CO_ENTIDADE;SG_UF\n21000001;MA\n"
        digest = hashlib.md5(contents, usedforsecurity=False).hexdigest().upper()

        with tempfile.TemporaryDirectory() as temporary_dir:
            input_dir = Path(temporary_dir)
            (input_dir / source_name).write_bytes(contents)
            (input_dir / "md5_microdados_ed_basica_2025.txt").write_text(
                f"{digest} *{source_name}\n", encoding="utf-8"
            )

            verified = verify_source_md5(input_dir, ["escola"])

        self.assertEqual(verified[source_name], digest)

    def test_rejects_source_file_with_hash_mismatch(self):
        source_name = "Tabela_Escola_2025_V2.csv"

        with tempfile.TemporaryDirectory() as temporary_dir:
            input_dir = Path(temporary_dir)
            (input_dir / source_name).write_bytes(b"changed")
            (input_dir / "md5_microdados_ed_basica_2025.txt").write_text(
                f"{'0' * 32} *{source_name}\n", encoding="utf-8"
            )

            with self.assertRaisesRegex(ValueError, "Hash MD5 divergente"):
                verify_source_md5(input_dir, ["escola"])


class OutputPolicyTests(unittest.TestCase):
    def test_refuses_to_overwrite_existing_processed_files_by_default(self):
        with tempfile.TemporaryDirectory() as temporary_dir:
            output_dir = Path(temporary_dir)
            (output_dir / "escolas_ma_2025.csv").write_text("existing", encoding="utf-8")

            with self.assertRaisesRegex(FileExistsError, "--overwrite"):
                check_output_policy(output_dir)

            check_output_policy(output_dir, overwrite=True)


class GrainValidationTests(unittest.TestCase):
    def make_school_frame(self):
        frame = pd.DataFrame(
            {
                "CO_ENTIDADE": ["21000001", "21000002"],
                "CO_REDE": pd.Series([1, 1], dtype="Int64"),
                "TP_DEPENDENCIA": pd.Series([3, 3], dtype="Int64"),
                "TP_LOCALIZACAO": pd.Series([2, 2], dtype="Int64"),
                "TP_SITUACAO_FUNCIONAMENTO": pd.Series([1, 2], dtype="Int64"),
            }
        )
        for column in SCHOOL_INFRASTRUCTURE_COLUMNS:
            frame[column] = pd.Series([1, pd.NA], dtype="Int64")
        return frame

    def test_school_allows_infrastructure_missing_for_non_active_school(self):
        frame = self.make_school_frame()

        summary = validate_school_frame(frame)

        self.assertEqual(summary["duplicate_CO_ENTIDADE"], 0)
        self.assertEqual(summary["rows_with_any_missing_infrastructure"], 1)

    def test_school_rejects_duplicate_entity_key(self):
        frame = self.make_school_frame()
        frame.loc[1, "CO_ENTIDADE"] = frame.loc[0, "CO_ENTIDADE"]

        with self.assertRaisesRegex(ValueError, "CO_ENTIDADE"):
            validate_school_frame(frame)

    def test_school_rejects_missing_categories(self):
        frame = self.make_school_frame()
        frame.loc[0, SCHOOL_CATEGORICAL_COLUMNS[0]] = pd.NA

        with self.assertRaisesRegex(ValueError, "categorias ausentes"):
            validate_school_frame(frame)

    def test_fact_table_rejects_duplicate_entity_key(self):
        frame = pd.DataFrame(
            {"CO_ENTIDADE": ["21000001", "21000001"], "QT_MAT_BAS": [5, 5]}
        )

        with self.assertRaisesRegex(ValueError, "CO_ENTIDADE duplicado"):
            validate_fact_frame(frame, "matricula")


if __name__ == "__main__":
    unittest.main()

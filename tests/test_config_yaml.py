from pathlib import Path

import yaml


ROOT = Path(__file__).resolve().parents[1]


def test_existing_repository_yaml_configs_parse():
    config_files = sorted((ROOT / "config").glob("*.yml"))
    workflow_files = [ROOT / ".github/workflows/gl-storage-scan.yml"]
    paths = config_files + workflow_files

    assert paths, "no YAML files selected for syntax validation"
    for path in paths:
        assert path.is_file(), f"missing YAML file: {path}"
        with path.open(encoding="utf-8") as stream:
            yaml.safe_load(stream)

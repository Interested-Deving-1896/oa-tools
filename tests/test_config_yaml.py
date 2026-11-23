from pathlib import Path

import yaml


ROOT = Path(__file__).resolve().parents[1]
YAML_CONFIGS = (
    "config/gitlab-subgroups.yml",
    "config/workflow-cost-profiles.yml",
    "config/workflow-priority-tiers.yml",
    "config/workflow-sync.yml",
    "config/template-manifest.yml",
    "config/template-consumers.yml",
)


def test_repository_yaml_config_files_parse():
    for relative_path in YAML_CONFIGS:
        path = ROOT / relative_path
        assert path.is_file(), f"missing YAML config: {relative_path}"
        with path.open(encoding="utf-8") as stream:
            yaml.safe_load(stream)

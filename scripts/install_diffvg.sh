#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIFFVG_DIR="${ROOT_DIR}/modules/diffvg"

if [[ ! -d "${DIFFVG_DIR}" ]]; then
  echo "diffvg source not found at ${DIFFVG_DIR}"
  echo "Clone it first:"
  echo "  mkdir -p modules && git clone --recursive https://github.com/BachiLi/diffvg.git modules/diffvg"
  exit 1
fi

cd "${ROOT_DIR}"

# Ensure submodules are initialized and on expected revisions.
# diffvg vendors an old pybind11 by default; newer macOS/Python toolchains require a newer pybind11.
git -C "${DIFFVG_DIR}" submodule update --init --recursive

# Force pybind11 submodule to a modern tag (needed for newer Python/CMake toolchains).
git -C "${DIFFVG_DIR}/pybind11" fetch --tags >/dev/null 2>&1 || true
git -C "${DIFFVG_DIR}/pybind11" reset --hard >/dev/null
git -C "${DIFFVG_DIR}/pybind11" clean -fd >/dev/null
git -C "${DIFFVG_DIR}/pybind11" checkout -q v2.11.1

# diffvg's repo includes a Poetry-only pyproject.toml that breaks pip/uv editable installs.
# The most reliable local path is to temporarily move it away and install via setup.py.
if [[ -f "${DIFFVG_DIR}/pyproject.toml" ]]; then
  mv "${DIFFVG_DIR}/pyproject.toml" "${DIFFVG_DIR}/pyproject.toml.bak"
  RESTORE_PYPROJECT=1
else
  RESTORE_PYPROJECT=0
fi

cleanup() {
  if [[ "${RESTORE_PYPROJECT}" -eq 1 ]]; then
    mv "${DIFFVG_DIR}/pyproject.toml.bak" "${DIFFVG_DIR}/pyproject.toml"
  fi
}
trap cleanup EXIT

# Ensure pip exists in the uv venv (uv may create a pip-less environment).
uv run python -m ensurepip --upgrade >/dev/null
uv run python -m pip install -U pip "setuptools<82" wheel >/dev/null

cd "${DIFFVG_DIR}"
rm -rf build
uv run python setup.py install

echo "Installed pydiffvg successfully."


---
name: python-repo-setup
description: >-
  Set up fresh-box uv Python tooling (no manual .venv, bare CLI via uv tool
  install, CI and pre-commit hooks with system python fallback) and polish
  README.md structure and style. Use when configuring a Python repo for uv,
  removing .venv boilerplate, or tightening a repository README.
---

# Python Repo Setup (`uv`) & README Style

## 1. Zero-`.venv` Fresh-Box Tooling (`uv` + System Fallback)

Target experience: any fresh macOS or Linux box (even with no preinstalled
Python or Homebrew) gets bare `<cli>` commands and dev checks without manual
`.venv` creation or activation.

### Install Flow (Documented in `README.md`)

```sh
# Once per machine (no preinstalled Python or Homebrew needed)
curl -LsSf https://astral.sh/uv/install.sh | sh

# Once per clone
uv tool install -e .
git config core.hooksPath tools/hooks
```

- `pyproject.toml` defines `[project.scripts]` (`<cli> = "<pkg>.cli:main"`) and
  `[project.optional-dependencies]` (`dev = ["ruff>=0.9"]`).
- `uv tool install -e .` provisions a supported Python, installs dependencies,
  and places bare `<cli>` on `PATH` without creating a `.venv/` inside the repo.

### Repo Plumbing

1. **`Makefile`** — auto-detect `uv` and fall back to system `python3`/`ruff`:
   ```makefile
   HAS_UV := $(shell command -v uv >/dev/null 2>&1 && echo 1)
   ifeq ($(HAS_UV),1)
   PYTHON ?= uv run --extra dev python
   RUFF ?= uv run --extra dev ruff
   else
   PYTHON ?= python3
   RUFF ?= ruff
   endif
   ```
2. **Pre-commit hook (`tools/hooks/pre-commit`)** — POSIX `sh` wrapper using
   `uv run --extra dev` when `uv` is present, falling back to `python3`/`ruff`:
   ```sh
   if command -v uv >/dev/null 2>&1; then
     run_py() { uv run --extra dev python "$@"; }
     run_ruff() { uv run --extra dev ruff "$@"; }
   else
     run_py() { python3 "$@"; }
     run_ruff() { ruff "$@"; }
   fi
   ```
3. **GitHub Actions (`.github/workflows/ci.yml`)** — use `astral-sh/setup-uv@v5`
   with `python-version` and `enable-cache: true`, then run
   `uv run --extra dev python tools/check_ci.py`.
4. **Locating sibling binaries in Python scripts** — check
   `Path(sys.executable).parent / "ruff"` *before*
   `Path(sys.executable).resolve().parent / "ruff"` (followed by
   `shutil.which("ruff")`) so symlinked `uv` venvs find their own binary first.
5. **Docs cleanup** — remove `.venv/bin/<cli>` prefixes everywhere; use bare
   `<cli>` (and `uv run python -m ...` for module-only commands).

## 2. README Structure & Style

When writing or tightening `README.md`:

1. **Intro (2–3 sentences):** state plainly what the project does, supported
   inputs/outputs, core approach, and public API entry point. Avoid buzzwords.
2. **Install:** fresh-box `uv` commands above followed by a single concise
   paragraph (3–4 lines) explaining what `uv` sets up and the `python3`/`ruff`
   fallback.
3. **Folder Roles:** scannable folder-first bullets instead of tables:
   ```markdown
   - `data/` *(tracked)* — ...
   - `workspace/` *(git-ignored, disposable)* — ...
   ```
4. **Repository Layout:** an aligned, annotated ASCII directory tree (including
   key subpackages, `tools/`, and git-ignored working directories). Do **not**
   duplicate a long `Path | Role` module table if `docs/ARCHITECTURE.md` already
   has a Module Map — link to it in one line instead.
5. **Documentation:** file-first bullets (`[docs/FILE.md](docs/FILE.md) — concise description`), never description-first tables.
6. **Verification, Hooks & CI:** put copy-pasteable `make` commands first,
   followed by compact bullets distinguishing:
   - **CI** (numbered checks + Python matrix),
   - **Pre-commit hook** (exact triggers/actions), and
   - **Local-only checks** (commands requiring git-ignored data).

## Verification

- Validate shell hooks with `sh -n tools/hooks/pre-commit`.
- Run `make check` (or `make lint` + test suite) and confirm no `.venv/`
  references remain (`git grep '\.venv'` should only match `.gitignore`).

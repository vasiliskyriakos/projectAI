# 🐍 New Python + Jupyter Project

A minimal, batteries-included starter for local data science with **Python**, **Jupyter**, and **VS Code** — plus one-command GitHub publishing.

## Quick Start
```bash
make setup   # create .venv, install Jupyter + ipykernel + core libs
make run     # run scripts/script.py (environment check)
```
Open `notebooks/starter.ipynb` in VS Code and select the kernel **Python (myenv)**.
If the `code` command is missing: VS Code → Cmd+Shift+P → *Shell Command: Install 'code' command in PATH*.

## Makefile Commands
- `make setup` – venv + Jupyter + kernel + ML libs
- `make code` – open VS Code here
- `make notebook` – start Jupyter Notebook (browser)
- `make lab` – install & start JupyterLab
- `make deps` – install from requirements.txt
- `make run` – run scripts/script.py in venv
- `make clean` – remove .venv

### GitHub
- `make github-setup` – install GitHub CLI and log in
- `make github-publish-gh` – init repo, create remote repo with gh, push to main
- `make publish MSG="..."` – quick commit & push

### Publish to GitHub (steps)
1. `brew install gh` (once), then `gh auth login`
2. From the project folder: `make github-publish-gh`
3. Daily updates: `make publish MSG="Update"`

## What’s included
- `.vscode/settings.json` – points VS Code to the project venv
- `requirements.txt` – core scientific stack
- `scripts/script.py` – environment sanity check
- `notebooks/starter.ipynb` – tiny demo notebook
- `.gitignore` – ignores `.venv/`, `__pycache__/`, `.ipynb_checkpoints/`, etc.

## Troubleshooting
- VS Code doesn’t open with `make code` → install the `code` CLI (Cmd+Shift+P → *Shell Command: Install 'code' command in PATH*)
- Pip uses system Python → run `make setup` so the venv is used
- Kernel not visible → `make kernel`, then reopen the notebook
- `gh: command not found` → `brew install gh`, then `gh auth login`
- SSH error `permission denied (publickey)` → add SSH key to GitHub or use HTTPS

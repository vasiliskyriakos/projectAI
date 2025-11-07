# Makefile — Python + Jupyter + VS Code + GitHub (no colors)

PY ?= python3
VENV ?= .venv
KERNEL ?= myenv

.PHONY: help setup env install-jupyter kernel install-ml code notebook lab clean deps run \
        git-init github-setup github-create github-publish-gh publish _git_sanity

help:
	@echo "Commands:"
	@echo "  make setup             -> .venv + Jupyter + kernel + ML libs"
	@echo "  make code              -> open VS Code here"
	@echo "  make notebook          -> start Jupyter Notebook (browser)"
	@echo "  make lab               -> install & start JupyterLab"
	@echo "  make deps              -> install from requirements.txt (optional)"
	@echo "  make run               -> run scripts/script.py inside the venv"
	@echo "  make clean             -> remove .venv"
	@echo "  --- GitHub ---"
	@echo "  make github-setup      -> install gh (Homebrew) & login"
	@echo "  make github-publish-gh -> init repo, create GitHub repo (gh) & push"
	@echo "  make publish           -> quick commit & push (MSG=\"...\")"

env:
	$(PY) -m venv $(VENV)
	. $(VENV)/bin/activate && pip install --upgrade pip

install-jupyter:
	. $(VENV)/bin/activate && pip install jupyter ipykernel

kernel:
	. $(VENV)/bin/activate && $(PY) -m ipykernel install --user --name $(KERNEL) --display-name "Python ($(KERNEL))"

install-ml:
	. $(VENV)/bin/activate && pip install -r requirements.txt

setup: env install-jupyter kernel install-ml

code:
	@if command -v code >/dev/null 2>&1; then code -n .; else open -n -a "Visual Studio Code" .; fi

notebook:
	. $(VENV)/bin/activate && jupyter notebook

lab:
	. $(VENV)/bin/activate && pip install jupyterlab && jupyter lab

deps:
	. $(VENV)/bin/activate && test -f requirements.txt && pip install -r requirements.txt || echo "No requirements.txt"

run:
	. $(VENV)/bin/activate && python scripts/script.py

clean:
	rm -rf $(VENV)

# ---------- Git / GitHub ----------
REPO_NAME ?= $(notdir $(shell pwd))
MSG ?= Update

git-init:
	@if ! command -v git >/dev/null 2>&1; then echo "git not found"; exit 1; fi
	@if [ ! -d .git ]; then git init && git branch -M main; else echo "git repo already exists"; fi
	@touch README.md
	@git add .
	@git commit -m "Initial commit" || true
	@echo "git init + first commit"

github-setup:
	@if ! command -v brew >/dev/null 2>&1; then echo "Homebrew not found. Install from https://brew.sh"; exit 1; fi
	brew install gh || true
	gh auth login
	@echo "gh ready"

# Use gh; infer repo name from folder
github-create:
	@if ! command -v gh >/dev/null 2>&1; then echo "gh (GitHub CLI) not found. Run: make github-setup"; exit 1; fi
	gh repo create --source=. --public --remote=origin --push
	@echo "GitHub repo created & pushed"

github-publish-gh: git-init github-create

_git_sanity:
	@if ! command -v git >/dev/null 2>&1; then echo "git not found"; exit 1; fi
	@if [ ! -d .git ]; then echo "Not a git repo. Run: make github-publish-gh"; exit 1; fi
	@if ! git remote | grep -q '^origin$$'; then echo "No 'origin' remote set. Run: make github-publish-gh"; exit 1; fi

publish: _git_sanity
	git add .
	@git diff --cached --quiet && echo "Nothing to commit" || git commit -m "$(MSG)" || true
	git push -u origin main
	@echo "Pushed to origin/main"

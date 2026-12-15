set shell := ["bash", "-euo", "pipefail", "-c"]
set positional-arguments

# List recipes
default:
    @just --list

# Format all files
fmt:
    stylua .
    alejandra --quiet .
    tombi format .
    rumdl fmt .
    shfmt --write .envrc
    just --fmt --unstable

# Check formatting of all files
check:
    stylua --check .
    alejandra --quiet --check .
    tombi format --check .
    rumdl fmt --check .
    shfmt --diff .envrc
    just --fmt --check --unstable

set shell := ["bash", "-euo", "pipefail", "-c"]
set positional-arguments

# List recipes
default:
    @just --list

# Format all files
fmt:
    #!/usr/bin/env bash
    set -euo pipefail
    run() {
        local out status=0
        out=$("$@" 2>&1) || status=$?
        if ((status)); then
            printf '%s\n' "$out" >&2
            return "$status"
        fi
    }
    run stylua .
    run alejandra --quiet .
    run tombi format .
    run rumdl fmt .
    run prettier --write '**/*.{json,yaml,yml}'
    run shfmt --write .envrc
    run just --fmt

# Check formatting of all files
check:
    stylua --check .
    alejandra --quiet --check .
    tombi format --check .
    rumdl fmt --check .
    prettier --check '**/*.{json,yaml,yml}'
    shfmt --diff .envrc
    just --fmt --check

set shell := ["bash", "-euo", "pipefail", "-c"]
set positional-arguments

# List recipes
default:
    @just --list

# Format Lua files with stylua
fmt:
    stylua .

# Check Lua formatting with stylua
check:
    stylua --check .

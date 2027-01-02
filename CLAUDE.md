# Neovim config

- This repo has no tests. Never add or run unit or integration checks,
  including throwaway test scripts, and never add test tooling.
- The only CI/CD is `.github/workflows/update.yml`, which updates `flake.lock` on
  `main` weekly. Never add other workflows, pipelines, or dependency update bots.
- Static checks in lefthook pre-commit and pre-push hooks are encouraged.
- Verify changes only with static checks (format, compile, build), and only when
  required: `nix develop -c just check`.

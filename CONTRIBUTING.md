# Contributing Guide

Thank you for considering contributing to this project!

## Getting Started
1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/REPO_NAME.git`
3. Create a branch: `git checkout -b feat/your-feature`
4. Make your changes following the code standards below
5. Run `flutter analyze` and `flutter test` - both must pass
6. Commit using Conventional Commits format
7. Push and open a Pull Request targeting `develop`

## Code Standards
- Keep the current feature-first structure organized by app capability
- Keep UI, constants, and reusable widgets separated where practical
- Prefer small, readable widgets and clear state ownership
- Write widget tests for user-facing behavior changes
- No hardcoded secrets or API keys

## Commit Messages
Format: `type(scope): description`
Types: feat, fix, docs, style, refactor, test, chore

## Pull Request Checklist
- [ ] `flutter analyze` passes with 0 errors
- [ ] `flutter test` passes
- [ ] Code follows the existing project structure
- [ ] No secrets or API keys committed
- [ ] PR description explains what and why

## Bug Reports
Open an issue with:
- Flutter version (`flutter --version`)
- Device/OS
- Steps to reproduce
- Expected vs actual behavior
- Screenshots if applicable

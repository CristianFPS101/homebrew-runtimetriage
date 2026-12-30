# RuntimeTriage packages

Install the [RuntimeTriage](https://github.com/CristianFPS101/RuntimeTriage) CLI to check Python and Node.js versions against project files and GitHub Actions workflows. This repository contains the project's own Homebrew tap and Scoop bucket. Both pin [v0.1.0-beta.2](https://github.com/CristianFPS101/RuntimeTriage/releases/tag/v0.1.0-beta.2), a prerelease.

## Homebrew

Run the following on macOS or Linux. The formula builds the tagged source with Go. Homebrew verifies its SHA-256 before building.

```sh
brew tap CristianFPS101/runtimetriage
brew install CristianFPS101/runtimetriage/runtimetriage
runtimetriage version
```

To remove the CLI and tap, run

```sh
brew uninstall CristianFPS101/runtimetriage/runtimetriage
brew untap CristianFPS101/runtimetriage
```

## Scoop

Use PowerShell with Scoop and Git on Windows x64 or ARM64. Scoop checks the hash of the release executable for your architecture.

```powershell
scoop bucket add runtimetriage https://github.com/CristianFPS101/homebrew-runtimetriage.git
scoop install runtimetriage/runtimetriage-beta
runtimetriage version
```

To remove the CLI and bucket, run

```powershell
scoop uninstall runtimetriage-beta
scoop bucket rm runtimetriage
```

## First scan

From a Python, JavaScript or TypeScript project, run `runtimetriage scan --summary`. A confirmed error returns exit code 1. Use `runtimetriage explain JS003` to see how the CLI compares conflicting Node.js requirements.

Installing through two package managers can leave multiple copies of the command on PATH. If you already have a copy, check its location before switching methods.

[Direct downloads and verification](https://github.com/CristianFPS101/RuntimeTriage/blob/main/docs/RELEASE.md#verify-a-download) · [GitHub Action](https://github.com/marketplace/actions/runtimetriage) · [Report a package problem](https://github.com/CristianFPS101/RuntimeTriage/issues) · [Security policy](https://github.com/CristianFPS101/RuntimeTriage/blob/main/SECURITY.md)

## Updating the packages

For each release, verify the upstream tag, source archive and Windows assets. Check the signed provenance for both binaries before updating the version, URLs and hashes. Run the package checks on a trusted candidate branch before updating the default branch. The workflows install software on disposable runners. Do not run unreviewed package manifests locally.

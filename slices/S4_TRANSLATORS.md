# Slice S4: Deterministic Lowering Rules (`bash` & `pwsh.exe`)

## 1. Zero-Interpolation Quoting Invariants
Translators MUST NEVER emit double-quoted strings (`"..."`), backticks, or unquoted variables:
* **POSIX `bash` (`quotePosix`):** Wrap in single quotes `'...'`; replace every internal single quote `'` with `'\''`.
* **PowerShell 7.7+ (`quotePwsh`):** Wrap in single quotes `'...'`; replace every internal single quote `'` with `''`.

## 2. Header Preamble Requirements
* **Generated `bash` scripts** must begin with:
  `#!/usr/bin/env bash`
  `set -euo pipefail`
  `IFS=$'\n\t'`
* **Generated `pwsh.exe` scripts** must begin with:
  `#Requires -Version 7.6`
  `Set-StrictMode -Version Latest`
  `$ErrorActionPreference = 'Stop'`

## 3. Byte-Exact File Emission
* `write_file` in PowerShell MUST use `[System.IO.File]::WriteAllBytes($path, [System.Text.Encoding]::UTF8.GetBytes($text))` rather than `Out-File` or `Set-Content` so line endings remain strict `LF` (`0x0A`) without UTF-8 BOM (`EF BB BF`), guaranteeing identical `SHA-256` hashes across WSL2 Ubuntu and Windows.

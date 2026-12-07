# AI.md — Agent Entry Point & Token-Slicing Protocol (`v0.0.1`)

## 1. Mandatory Ingestion Protocol
Any AI agent (`agy`, `copilot-cli`, local `Ollama`, MCP worker) reading this archive MUST follow token-minimal slicing:
1. **Never bulk-load all files** unless explicitly instructed to perform a full forensic audit.
2. **Bootstrap with Layer 0 + Layer 1 only:** Read `02_ABSTRACT.md` and `01_TOC.md` (~450 tokens) to orient.
3. **Load only task-relevant slices:**
   * Bootstrapping a new agent via `> ingest this.md` -> `appendix/A1_INGEST_QUINE.md`
   * Formatting or validating tool calls -> `slices/S2_ZTSHIM_WIRE.md` + `slices/S3_CAPABILITIES.md`
   * Translating IR to `bash` or `pwsh.exe` v7.7+ -> `slices/S1_MINICLI_CORE.md` + `slices/S4_TRANSLATORS.md`
   * Writing or verifying Lean 4 theorems -> `slices/S1_MINICLI_CORE.md` + `slices/S5_LEAN_PROOFS.md`
   * Claiming directories across concurrent agents -> `slices/S8_AOM_OWNERSHIP.md`
   * Generating `100x100` schematic tiles -> `slices/S6_TILE_IR.md`
   * Reconciling outputs across planes -> `slices/S7_CROSS_PLANE.md`
   * Reviewing session history & decisions -> `ledger/SESSION_261206_FORENSICS.md` + `ledger/OPTIONS_DECISIONS.ndjson`

## 2. Slicing Request Convention
Request missing slices using exact paths and headings:
`SLICE_REQUEST: slices/S2_ZTSHIM_WIRE.md#3-canonical-error-codes`

## 3. Zero-Trust Output Rule
Never emit raw shell command strings or unquoted heredocs. Emit strictly typed `zt-shim` JSON frames or `MiniCLI` AST constructors scoped to your assigned `<plane_id>`.

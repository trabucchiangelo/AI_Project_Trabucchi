# Where a language-based face recogniser goes wrong, and why

AI agents recognise faces through words: a local vision-language model describes 40 anonymous
subjects, the same model picks the subject of a test photo from those descriptions, a second
model audits the descriptions. The project maps the errors — which, where, how often, with what
evidence — against a PCA benchmark.

**Status:** code, tests and local models work. The final run is
`code/runs/20261201-155104-local` (design `code/plan.md › D14`); run 1
(`20261129-162059-local`, stopped at about a quarter of its grid) is kept in the author's archive, not delivered. The report is written from
this run (`code/README.md › Status`).

| What | Where |
|---|---|
| Report: error analysis, reflection (PDF) | `ERROR_ANALYSIS.pdf`, `REFLECTION.pdf` (Word sources in `report/`) |
| LLM errors vs PCA errors, ready for the analysis (Word, with example photos), with the PCA registered before the run (39 components at k = 1, 50 at k = 6); the report's Table 1 compares with PCA2 instead (`pca2_vs_llm.json`) | `code/results/<run>/errors_ai_vs_pca.docx`, written by the analysis step that `RUN.cmd` runs after every run |
| Code and tests | `code/` (overview: `code/README.md`; tests: `code/checks/`) |
| Design, deviations, decisions | `code/plan.md` |
| Every error found (coding agent and AI agents) | `code/mistakes.md` |
| Saved model outputs | `code/runs/` (raw), `code/results/` (derived) |
| Verify | `RUN.cmd` |
| Models: specs and how to re-run the study | `MODELS.md` |

## How it works

One run, step by step, and the file where each step leaves its trace (`code/runs/<run>/`):

1. **Data.** 400 grayscale photos, 40 subjects × 10 (`code/data/`). In the final run, 4 photos per
   subject are test photos (160 in all) and the other 6 the gallery; descriptions are written from 1 or
   from all 6 gallery photos (`folds.json`, `code/plan.md › D14`). The first run used five folds of
   2 test photos and is kept as run 1.
2. **Orchestrator** (language model with tools) runs the grid of stages. The tools enforce the
   rules (no test photo in a gallery context, stage order, retry cap); every tool call and every
   refused action is logged (`orchestrator_trace.jsonl`, `state.json`).
3. **Descriptor** (vision model, Qwen3-VL 4B): from 1 or 6 gallery photos of a subject, a JSON with
   6 attributes and a short description (`descriptions_f<fold>_k<k>.jsonl`).
4. **Verificator** (a different vision model, Gemma 3 4B): checks each description against the
   photos it was written from. An audit, not a filter (`verifications_*.jsonl`).
5. **Identificator** (Qwen3-VL 4B): one test photo and the 40 descriptions, shuffled, with anonymous
   labels; returns a top-3 (`identifications_*.jsonl`).
6. **PCA benchmark** (the author's own PCA code) on exactly the same split (`pca_f*.jsonl`).
7. **Analysis** (Python, not an AI): accuracy, statistical tests, the source of every wrong
   identification, and the LLM's errors set against PCA's photo by photo (`code/results/<run>/`:
   `metrics.json`, `error_attribution.csv`, `ai_vs_pca_errors.csv`, `errors_ai_vs_pca.docx`). Analyses
   added after the results, labelled post hoc in `code/plan.md` (D16–D26): PCA matched to the LLM's accuracy
   (D16, `pca_matched.json`), the tie-breaking of the identificator (D17, `ties.json`), PCA with the
   same 39 components at both k (D18, `pca_same_n.json`), a hybrid of PCA and the LLM's attributes
   (D19, `hybrid.json`, cited in the reflection as post hoc evidence, D23); the example photos of the error analysis
   and every fact quoted about them (D20; four of them chosen by the author, D25; `examples.json`); the people whose glasses come and go
   across their photos (D21, `glasses_variation.json`); the report's main comparison, the LLM against
   PCA with 2 components at both k, which makes a comparable number of errors at k = 1 and is more accurate at k = 6 (D22,
   `pca2_vs_llm.json`, `pca2_vs_llm_photos.csv`); whether a wrong description makes a person harder to
   recognise, i.e. whether the PERCEPTION label points to a cause (D26, `perception_base_rate.json`: it does not).

Every model call — what was sent (hashed), the raw answer, tokens and time — is in `calls.jsonl`;
the model files used, with their SHA-256, are in `manifest.json`. Real answers of the local models
are already saved in `code/runs/_smoke_local/calls.jsonl`.

## How to verify

1. **Double-click `RUN.cmd`.** With the Python bundled in `code/runtime/` (nothing to install, no
   model needed) it recomputes metrics and error attribution from the raw records of the final run
   and runs every check. It takes about 15 minutes (measured on the author's laptop CPU); the window
   prints each step as it runs and ends with the test summary. All must pass; skipped checks print their reason. The checks prove that:
   no test photo reached a description, an audit or the PCA basis; the PCA file is
   unchanged and agrees with an independent implementation; every saved answer re-validates and
   maps to the right subject; the identificator saw only anonymous labels and descriptions;
   nothing valid was regenerated; the top-1 accuracy of every registered condition (LLM, PCA with
   39, 50 and 200 components) recomputes exactly from the raw records; the orchestrator's counts of
   incidents and failed units match the records (its stage count does not, `code/mistakes.md › M49`).
   The post hoc results (D16–D23 and D26, PCA2 included) are rewritten from the raw records by the same
   step but are not checked against an independent computation.
2. **Check a few cases by hand.** Take a row of `code/results/<run>/error_attribution.csv`; look at
   that test photo in `code/data/raw/` (subject `s` is folder `s{s+1:02d}`, photo `p` is file
   `{p+1}.pgm`) and at the description in `code/results/<run>/descriptions.csv`; read the model's
   raw answer in `calls.jsonl`. The photos shown in the error analysis are listed, with their
   facts, in `code/results/<run>/examples.json`.
3. **Read the record.** `code/plan.md` holds the design fixed before any result and every dated
   deviation; `code/mistakes.md` every error found, who made it, how it was found and the fix.

The models themselves (four weight files, 6.7 GB) are not included: they are needed only to re-run the study, not to
verify it. Their specs (exact files, hashes, runtime, parameters) and how to re-run with them are in `MODELS.md`.

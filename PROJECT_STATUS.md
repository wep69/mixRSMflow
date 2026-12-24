# mixRSMflow 0.13.0.9007 development snapshot

Current audit: 2026-12-11. Baseline: uploaded archive, version 0.1.0.9000 (commit de8a9a5e1253137effbf674b30b36d973dc34b5c as listed in ZIP).

Source implementation updated. No R/Rscript was available in the development environment. No runtime certification, build, testthat result, rendered vignette or CRAN check is claimed. The previous documentation and monographs describe the historical baseline; where they disagree with this file and the new audit, this file takes precedence. Existing authors and maintainer metadata preserved. The original nested source archive and duplicate documentation ZIP were removed from the new source tree; their underlying monographs remain.

See UPDATE_AUDIT_20261210.md for prioritized requirements, evidence and limitations. The package is not released as 1.0.0.

Cornell third edition PDF received and inspected selectively. Independent numerical benchmark executed in Python; R tests NOT_RUN. See inst/metadata/cornell_traceability.csv and inst/metadata/cornell_benchmark.json.

Subphase 02A: geometry changes and independent benchmark, see GEOMETRY_02A.md. R execution remains NOT_RUN.

Subphase 02B: see GEOMETRY_02B.md and inst/metadata/cornell_faces_benchmark.json. Cornell 4.65 discrepancy requires review. R NOT_RUN.

Subphase 02C: see GEOMETRY_02C.md and inst/metadata/cornell_candidates_benchmark.json. R NOT_RUN. Phase 02 implementation closed with validation gates open.

Subphase 03A: normalized information and integration support implemented; independent benchmark passed; R execution pending. See OPTIMALITY_03A.md.

Subphases 03B, 03C, 04A: finite-support search, weighted evaluation, augmentation and classical model audit. See OPTIMALITY_03B_03C_MODELS_04A.md. Independent Python 41/41; R NOT_RUN.

Subphases 04B, 04C, 05A: alternative bases, linear restrictions and IMSE, factorial process bases. See MODELS_04B_04C_PROCESS_05A.md. Independent Python 34/34; R NOT_RUN.

Subphases 05B, 05C, 06A: mixture-amount, fixed category profiles, replicated split plots, covariance diagnostics and directional contrasts. Independent reference checks 26/26. R NOT_RUN. See STRUCTURED_05B_05C_EFFECTS_06A.md and v13-food-industrial-mixtures.

Subphase 06B: shared coefficient resamples, pointwise percentile/pairs BCa intervals and finite-grid simultaneous trace bands. R NOT_RUN. See TRACE_BOOTSTRAP_06B.md.

Subphase 06C: additive departures, path importance and aggregation contrasts implemented; independent benchmarks and static checks only. R NOT_RUN. See BLENDING_SCREENING_06C.md.

Subphase 07A: continuous feasible multi-start refinement and economic optimization implemented; R runtime NOT_RUN. See OPTIMIZATION_07A.md.

Subphase 07B: constrained multiresponse and economic compromise, overlay and asymmetric desirability. Independent reference checks 26/26; R NOT_RUN. See MULTIRESPONSE_07B.md.

Subphase 07C: finite-support Pareto and compromise methods, sensitivity and epsilon constraints; Python reference checks 33/33. R NOT_RUN. See PARETO_07C.md. Phase 07 source implementation advanced; continuous multiobjective search and runtime certification remain open.

Subphase 08A: joint response-vector resampling and finite-support reoptimization, marginal percentile intervals and explicit feasibility/failure status; independent Python checks 25/25. R NOT_RUN. See JOINT_BOOTSTRAP_08A.md. Hierarchical resampling and specification probability remain open.

Subphase 08B: Gaussian mixed-model parametric and nested outer-cluster cases bootstrap; finite mean-response optimization, variance/covariance uncertainty and diagnostics. See HIERARCHICAL_BOOTSTRAP_08B.md. R NOT_RUN.

08B-R1: optional PSOCK and bootstrap event diagnostics; R runtime NOT_RUN. 08C remains reserved for 0.9.0.9003.

Subphase 08C: joint and marginal conformity, uncertainty maps and finite-support stability implemented; Python references 22/22; R NOT_RUN. See CONFORMITY_08C.md. Phase 08 implementation closed for the supported independent Gaussian scope, with validation gates open.

Subphase 09A: see TERNARY_GRAPHICS_09A.md; R runtime NOT_RUN.

Subphase 09B: explicit triangular/volumetric connectivity, marching tetrahedra and fixed-component slices; R NOT_RUN. See SPATIAL_GRAPHICS_09B.md.

Subphase 09C: Cornell GH effect biplot, separate prediction PCA, publication helpers and HTML export. Independent 18/19 checks; coefficient discrepancy documented; static audits PASS; R NOT_RUN. See PUBLICATION_GRAPHICS_09C.md.

Subphase 09D: binary graphics and one-dimensional polytope paths; see BINARY_GRAPHICS_09D.md. R runtime NOT_RUN. 09E and 09F are reserved for binary optimization and process surfaces.

Subphase 09E: binary decision graphics, finite-support diagnostics and bootstrap visualization. See BINARY_DECISION_09E.md. R NOT_RUN.

Subphase 09F: binary mixture-process and amount graphics, Shiny controls and numerical references. See BINARY_PROCESS_09F.md. Phase 09 source implementation closes with runtime, visual and rsmFlow compatibility gates open; 09C rounded-coefficient benchmark remains unresolved.

Subphase 10A: unrounded scientific data tables and localized display; classical models only. R NOT_RUN. See SCIENTIFIC_TABLES_10A.md.

Subphase 10B: scientific decision and uncertainty tables; R NOT_RUN. See DECISION_TABLES_10B.md.

Subphase 10C: scientific exports, report integration and analysis bundles. See SCIENTIFIC_EXPORT_10C.md and inst/metadata/table_export_benchmark_10C.json. R runtime, Word/Excel/PDF rendering and round-trip tests NOT_RUN. Phase 10 implementation closed with validation gates open.

Subphase 11A: documentation and metadata consolidation; current validation claims reset to NOT_RUN, reference records synchronized, public API inventory and open gates added. No statistical code changed. See DOCUMENTATION_AUDIT_11A.md.

Subphase 11B: examples, tutorials and textual coverage expanded. No statistical algorithm changes. See TUTORIALS_11B.md. R runtime NOT_RUN.

Subphase 11C: offline PDF/HTML teaching material, API index and historical benchmark catalogue. No statistical code modifications; no benchmark rerun. R NOT_RUN. See TEACHING_MATERIALS_11C.md.

Subphase 12A: integration tests and test coverage inventory. All R gates remain NOT_RUN. See INTEGRATION_AUDIT_12A.md.

Subphase 12B: see NUMERICAL_REVIEW_12B.md. Historical benchmarks replayed; geometric discrepancy retained, biplot coefficient discrepancy explained by rounding sensitivity; independent coverage experiment and stable log contrasts. R NOT_RUN.

12C: local Windows validation runner supplied; runtime NOT_RUN in the development environment. Release requires exact candidate revalidation and explicit manual gates. See LOCAL_VALIDATION_12C.md.

Local validation (2026-12-23, external evidence): the frozen 0.13.0.9003 snapshot failed `R CMD build` (argument-matching bugs in joint bootstrap and binary-process plots); successors 0.13.0.9004/0.13.0.9005 fix those bugs plus multiopt amount naming, non-ASCII code strings and Rd usage defects. Manual gates M01-M10 and scientific open gates (open_gates_12B.csv G06/G09/G10/G11) remain open; no CRAN/GitHub release was authorized by the runner.

Win-builder cycle (2026-12-24): 0.13.0.9005 returned `Status: 1 NOTE` on R-oldrelease; its URL subitem (ScienceDirect HTTP 403 in vignette v18) is fixed in 0.13.0.9006 by using the DOI. The 0.13.0.9006 candidate was revalidated as an exact-version local run (12 PASS, 2 REVIEW, 0 FAIL; R-oldrelease `Status: 1 NOTE` with no URL subitem). In 0.13.0.9007 every non-executed code block was tested: there are no `\dontrun` examples; the eight `eval=FALSE` chunks and the v01-v11 display blocks were executed sequentially per vignette (457 blocks, 0 errors) and the vignette documentation drift found (designs/models not estimable for the declared quadratic basis, obsolete argument names, wrong diagnostic function for mixed fits, saturated segmented example, signature pseudocode in an R fence) was corrected without changing package code.

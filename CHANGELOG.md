# Changelog

## 1.0.0 (2026-12-15)

- Initial release of `the_face_report`.
- Added `TheFaceReport::Guide` with offline bundled 6-shape eyewear, hairstyle, and beard guides plus the deterministic 4-question (81-path) face shape classifier.
- Added `TheFaceReport::Proportions` for deterministic face ratio, facial thirds, and measurement-based shape classification math.
- Added `TheFaceReport::Dataset` with the CC-BY 4.0 Aug–Oct 2026 benchmark dataset (2,048,842 face shape analyses and 2,015,960 symmetry score bands, DOI `10.5281/zenodo.24868025`).
- Added `TheFaceReport::Client` (`Net::HTTP` client with strict allowlists and 5s timeouts) and the `the-face-report` executable CLI.

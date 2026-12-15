# frozen_string_literal: true

module TheFaceReport
  module Dataset
    PERIOD_START = "2026-08-01"
    PERIOD_END = "2026-10-31"
    RANGE_LABEL = "1 August to 31 October 2026"
    TOTAL_ANALYSES = 2_048_842
    TOTAL_SYMMETRY_ANALYSES = 2_015_960
    ENGINE_VERSION = "2026-07-22-symmetry-v3-face-shape-v2"
    EXTRACTED_UTC = "2026-11-12"
    LICENSE = "CC-BY-4.0"
    DOI = "10.5281/zenodo.24868025"
    DOI_URL = "https://doi.org/10.5281/zenodo.24868025"
    SOURCE_URL = "https://thefacereport.com/guides/face-shape-statistics"
    FACE_SHAPE_CSV_URL = "https://thefacereport.com/data/face-shape-statistics-2026-08-01-to-2026-10-31-v1.csv"
    SYMMETRY_CSV_URL = "https://thefacereport.com/data/symmetry-score-bands-2026-08-01-to-2026-10-31-v1.csv"
    NOTE = "Shares are of face shape analyses run on The Face Report, not of people: " \
           "someone who ran the tool twice is counted twice, and the people who use " \
           "the site are not a sample of any population."

    FACE_SHAPES = [
      {
        shape: "oval",
        label: "Oval",
        analyses: 1_003_805,
        share_percent: 49.0,
        analyses_august: 233_629,
        analyses_september: 351_258,
        analyses_october: 418_918
      }.freeze,
      {
        shape: "oblong",
        label: "Oblong",
        analyses: 296_546,
        share_percent: 14.5,
        analyses_august: 70_060,
        analyses_september: 102_285,
        analyses_october: 124_201
      }.freeze,
      {
        shape: "square",
        label: "Square",
        analyses: 291_996,
        share_percent: 14.3,
        analyses_august: 70_787,
        analyses_september: 106_004,
        analyses_october: 115_205
      }.freeze,
      {
        shape: "round",
        label: "Round",
        analyses: 203_369,
        share_percent: 9.9,
        analyses_august: 49_573,
        analyses_september: 71_790,
        analyses_october: 82_006
      }.freeze,
      {
        shape: "heart",
        label: "Heart",
        analyses: 142_197,
        share_percent: 6.9,
        analyses_august: 34_207,
        analyses_september: 48_794,
        analyses_october: 59_196
      }.freeze,
      {
        shape: "diamond",
        label: "Diamond",
        analyses: 110_929,
        share_percent: 5.4,
        analyses_august: 27_039,
        analyses_september: 39_920,
        analyses_october: 43_970
      }.freeze
    ].freeze

    SYMMETRY_BANDS = [
      { band: "Below 50", analyses: 268_260, share_percent: 13.3 }.freeze,
      { band: "50 to 59", analyses: 157_349, share_percent: 7.8 }.freeze,
      { band: "60 to 69", analyses: 273_769, share_percent: 13.6 }.freeze,
      { band: "70 to 79", analyses: 467_439, share_percent: 23.2 }.freeze,
      { band: "80 to 89", analyses: 650_936, share_percent: 32.3 }.freeze,
      { band: "90 to 94", analyses: 189_333, share_percent: 9.4 }.freeze,
      { band: "95 to 100", analyses: 8_874, share_percent: 0.4 }.freeze
    ].freeze

    def self.face_shapes
      FACE_SHAPES.map(&:dup)
    end

    def self.symmetry_bands
      SYMMETRY_BANDS.map(&:dup)
    end

    def self.for_shape(shape)
      clean = shape.to_s.strip.downcase
      found = FACE_SHAPES.find { |row| row[:shape] == clean }
      found ? found.dup : nil
    end

    def self.summary
      {
        period_start_utc: PERIOD_START,
        period_end_utc: PERIOD_END,
        range_label: RANGE_LABEL,
        total_analyses: TOTAL_ANALYSES,
        total_symmetry_analyses: TOTAL_SYMMETRY_ANALYSES,
        engine_version: ENGINE_VERSION,
        extracted_utc: EXTRACTED_UTC,
        license: LICENSE,
        doi: DOI,
        doi_url: DOI_URL,
        source_url: SOURCE_URL,
        face_shape_csv_url: FACE_SHAPE_CSV_URL,
        symmetry_csv_url: SYMMETRY_CSV_URL,
        note: NOTE,
        shapes: face_shapes,
        symmetry_bands: symmetry_bands
      }
    end
  end
end

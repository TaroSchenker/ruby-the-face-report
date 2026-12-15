# the_face_report

Zero-dependency Ruby gem and CLI for offline face shape proportion math, the 4-question (81-path) style finder, eyewear/haircut/beard style guides for all 6 shapes (`oval`, `round`, `square`, `heart`, `diamond`, `oblong`), the CC-BY 4.0 2.05M-analysis reference benchmark, and an optional `Net::HTTP` client for the public [The Face Report API](https://thefacereport.com/developers).

Compatible with Ruby 2.6+ with zero runtime dependencies.

- **Homepage:** [thefacereport.com](https://thefacereport.com)
- **Developer Docs:** [thefacereport.com/developers](https://thefacereport.com/developers)
- **Benchmark Dataset:** [thefacereport.com/guides/face-shape-statistics](https://thefacereport.com/guides/face-shape-statistics) (DOI [`10.5281/zenodo.24868025`](https://doi.org/10.5281/zenodo.24868025))
- **License:** MIT (code); CC-BY 4.0 (bundled statistical dataset)

## Installation

```bash
gem install the_face_report
```

Or add to your `Gemfile`:

```ruby
gem "the_face_report", "~> 1.0"
```

## Quickstart

```ruby
require "the_face_report"

# 1. Offline 81-path proportion classifier
result = TheFaceReport::Guide.classify(
  face_length: 1,
  forehead: 1,
  jaw_width: 1,
  jawline: 0
)
puts result[:primary]["label"]            # => "Oval"
puts result[:primary]["eyewear"]["best"]  # => ["Rectangular", "Aviator", "Cat-eye", "Round"]

# 2. Look up eyewear, hairstyles, or beards for any of the 6 shapes
oval = TheFaceReport::Guide.lookup("oval")
puts oval["guides"]["eyewear"]
# => "https://thefacereport.com/guides/glasses-for-oval-face"

# 3. Deterministic measurement ratios & facial thirds math
ratios = TheFaceReport::Proportions.ratios(
  face_length: 19.0,
  cheekbone_width: 14.5,
  forehead_width: 13.4,
  jaw_width: 12.0
)
puts ratios[:length_to_width] # => 1.3103

thirds = TheFaceReport::Proportions.facial_thirds(upper: 6.3, middle: 6.4, lower: 6.3)
puts thirds[:middle_pct]      # => 33.68

# 4. Bundled 2,048,842-analysis Aug-Oct 2026 benchmark dataset
puts TheFaceReport::Dataset::TOTAL_ANALYSES # => 2048842
puts TheFaceReport::Dataset::DOI            # => "10.5281/zenodo.24868025"

# 5. Optional live REST API client (keyless, 5s timeout, strict allowlists)
client = TheFaceReport::Client.new
styles = client.face_shape_styles("oval", category: "eyewear")
stats  = client.face_shape_stats
```

## CLI

```bash
the-face-report classify 1110
the-face-report classify --face-length 0 --forehead 2 --jaw-width 0 --jawline 2 --json
the-face-report guide diamond --category eyewear
the-face-report ratios --length 19.0 --cheekbone 14.5 --forehead 13.4 --jaw 12.0 --jawline in_between
the-face-report stats --symmetry
```

## Scope & factual note

Style recommendations are cosmetic proportion guidelines for eyewear, haircuts, and beard styling—not clinical, medical, or biometric assessments. Statistical shares reflect analyses run on The Face Report from 1 August to 31 October 2026 (repeat runs are counted separately; site visitors are not a general demographic sample).

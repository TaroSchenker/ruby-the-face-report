# frozen_string_literal: true

require_relative "lib/the_face_report/version"

Gem::Specification.new do |spec|
  spec.name          = "the_face_report"
  spec.version       = TheFaceReport::VERSION
  spec.authors       = ["Taro Schenker"]
  spec.email         = ["contact@thefacereport.com"]

  spec.summary       = "Zero-dependency face shape style finder, proportion ratio math, 2.05M-analysis dataset, CLI, and The Face Report API client"
  spec.description   = "Bundle offline 6-shape eyewear, haircut, and beard style guides, the deterministic 4-question (81-path) face shape classifier, proportion and facial thirds ratio utilities, the CC-BY 4.0 2.05M-analysis Aug-Oct 2026 reference dataset, a CLI executable, and an optional Net::HTTP client for the public The Face Report REST API."
  spec.homepage      = "https://thefacereport.com"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.6.0"

  spec.metadata = {
    "homepage_uri"      => "https://thefacereport.com",
    "documentation_uri" => "https://thefacereport.com/developers",
    "source_code_uri"   => "https://github.com/TaroSchenker/ruby-the-face-report",
    "bug_tracker_uri"   => "https://github.com/TaroSchenker/ruby-the-face-report/issues",
    "changelog_uri"     => "https://github.com/TaroSchenker/ruby-the-face-report/releases"
  }

  spec.files = [
    "LICENSE",
    "README.md",
    "CHANGELOG.md",
    "exe/the-face-report",
    "lib/the_face_report.rb",
    "lib/the_face_report/version.rb",
    "lib/the_face_report/guide.rb",
    "lib/the_face_report/proportions.rb",
    "lib/the_face_report/dataset.rb",
    "lib/the_face_report/client.rb",
    "lib/the_face_report/data/style-finder-data.json"
  ]
  spec.bindir        = "exe"
  spec.executables   = ["the-face-report"]
  spec.require_paths = ["lib"]
end

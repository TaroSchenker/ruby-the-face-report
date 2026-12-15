# frozen_string_literal: true

require "minitest/autorun"
require "json"
require "open3"
require_relative "../lib/the_face_report"

class TheFaceReportTest < Minitest::Test
  def test_six_shapes_complete_and_valid
    shapes = TheFaceReport::Guide.shapes
    assert_equal 6, shapes.length
    assert_equal %w[oval round square heart diamond oblong], shapes.map { |s| s["shape"] }

    oval = TheFaceReport::Guide.lookup("Oval")
    assert_equal "Oval", oval["label"]
    assert_equal "https://thefacereport.com/guides/glasses-for-oval-face", oval["guides"]["eyewear"]
    refute_empty TheFaceReport::Guide.eyewear("oval")["best"]
    refute_empty TheFaceReport::Guide.hairstyles("oval")["women"]
    refute_empty TheFaceReport::Guide.beards("oval")["best"]
    assert_nil TheFaceReport::Guide.lookup("nonexistent")
  end

  def test_all_81_classifier_paths_resolve
    assert_equal 4, TheFaceReport::Guide.questions.length
    seen = {}
    count = 0
    [0, 1, 2].each do |fl|
      [0, 1, 2].each do |fh|
        [0, 1, 2].each do |jw|
          [0, 1, 2].each do |jl|
            res = TheFaceReport::Guide.classify(face_length: fl, forehead: fh, jaw_width: jw, jawline: jl)
            by_key = TheFaceReport::Guide.classify_key("#{fl}#{fh}#{jw}#{jl}")
            assert_equal res[:key], by_key[:key]
            assert_equal res[:primary]["shape"], by_key[:primary]["shape"]
            assert_includes TheFaceReport::Guide::SHAPES, res[:primary]["shape"]
            seen[res[:primary]["shape"]] = true
            count += 1
          end
        end
      end
    end
    assert_equal 81, count
    assert_equal 6, seen.keys.length
  end

  def test_classifier_rejects_invalid_inputs
    assert_raises(ArgumentError) { TheFaceReport::Guide.classify_key("9999") }
    assert_raises(ArgumentError) { TheFaceReport::Guide.classify_key("111") }
    assert_raises(ArgumentError) do
      TheFaceReport::Guide.classify(face_length: 3, forehead: 1, jaw_width: 1, jawline: 1)
    end
  end

  def test_proportions_ratios_and_facial_thirds
    r = TheFaceReport::Proportions.ratios(
      face_length: 19.0,
      cheekbone_width: 14.5,
      forehead_width: 13.4,
      jaw_width: 12.0
    )
    assert_in_delta 1.3103, r[:length_to_width], 0.001
    assert_in_delta 0.9241, r[:forehead_to_cheekbone], 0.001
    assert_in_delta 0.8276, r[:jaw_to_cheekbone], 0.001
    assert_in_delta 1.1167, r[:forehead_to_jaw], 0.001
    assert_equal "cheekbones", r[:widest_zone]

    t = TheFaceReport::Proportions.facial_thirds(upper: 6.3, middle: 6.4, lower: 6.3)
    assert_in_delta 100.0, t[:upper_pct] + t[:middle_pct] + t[:lower_pct], 0.05
    assert_in_delta 33.68, t[:middle_pct], 0.05
  end

  def test_proportions_suggest_shape_covers_all_six_archetypes
    cases = {
      "oval"    => { face_length: 19.0, cheekbone_width: 14.5, forehead_width: 13.4, jaw_width: 12.0, jawline: :in_between },
      "round"   => { face_length: 15.5, cheekbone_width: 14.5, forehead_width: 13.5, jaw_width: 13.0, jawline: :rounded },
      "square"  => { face_length: 15.8, cheekbone_width: 14.5, forehead_width: 14.3, jaw_width: 14.0, jawline: :angular },
      "heart"   => { face_length: 18.5, cheekbone_width: 14.5, forehead_width: 14.6, jaw_width: 10.2, jawline: :in_between },
      "diamond" => { face_length: 18.5, cheekbone_width: 14.5, forehead_width: 12.0, jaw_width: 10.5, jawline: :angular },
      "oblong"  => { face_length: 21.5, cheekbone_width: 14.0, forehead_width: 13.6, jaw_width: 13.0, jawline: :in_between }
    }
    cases.each do |expected, args|
      res = TheFaceReport::Proportions.suggest_shape(**args)
      assert_equal expected, res[:primary]["shape"], "Expected #{expected} for #{args.inspect}"
    end
  end

  def test_proportions_rejects_non_positive_values
    assert_raises(ArgumentError) do
      TheFaceReport::Proportions.ratios(face_length: 0, cheekbone_width: 14, forehead_width: 13, jaw_width: 12)
    end
    assert_raises(ArgumentError) do
      TheFaceReport::Proportions.facial_thirds(upper: -1, middle: 6, lower: 6)
    end
  end

  def test_dataset_totals_and_doi
    shape_sum = TheFaceReport::Dataset.face_shapes.map { |r| r[:analyses] }.reduce(0, :+)
    assert_equal 2_048_842, shape_sum
    assert_equal TheFaceReport::Dataset::TOTAL_ANALYSES, shape_sum

    TheFaceReport::Dataset.face_shapes.each do |row|
      assert_equal row[:analyses], row[:analyses_august] + row[:analyses_september] + row[:analyses_october]
    end

    sym_sum = TheFaceReport::Dataset.symmetry_bands.map { |r| r[:analyses] }.reduce(0, :+)
    assert_equal 2_015_960, sym_sum
    assert_equal "10.5281/zenodo.24868025", TheFaceReport::Dataset::DOI
  end

  def test_client_enforces_strict_allowlists
    client = TheFaceReport::Client.new
    assert_raises(ArgumentError) { client.face_shape_styles("../etc/passwd") }
    assert_raises(ArgumentError) { client.face_shape_styles("triangle") }
    assert_raises(ArgumentError) { client.face_shape_styles("oval", category: "invalid") }
  end

  def test_cli_commands_execute_cleanly
    cli = File.expand_path("../exe/the-face-report", __dir__)
    out, err, status = Open3.capture3("/usr/bin/ruby", cli, "classify", "1220", "--json")
    assert status.success?, "CLI classify failed: #{err}"
    assert_equal "heart", JSON.parse(out)["primary"]["shape"]

    out2, err2, status2 = Open3.capture3("/usr/bin/ruby", cli, "guide", "diamond", "--category", "eyewear", "--json")
    assert status2.success?, "CLI guide failed: #{err2}"
    assert_includes JSON.parse(out2)["eyewear"]["best"], "Cat-eye"

    out3, err3, status3 = Open3.capture3("/usr/bin/ruby", cli, "ratios", "--length", "19", "--cheekbone", "14.5", "--forehead", "13.4", "--jaw", "12", "--json")
    assert status3.success?, "CLI ratios failed: #{err3}"
    assert_equal "oval", JSON.parse(out3)["primary"]["shape"]

    out4, err4, status4 = Open3.capture3("/usr/bin/ruby", cli, "stats", "--symmetry")
    assert status4.success?, "CLI stats failed: #{err4}"
    assert_includes out4, "2048842"
    assert_includes out4, "10.5281/zenodo.24868025"
  end

  def test_live_api_client_smoke
    skip "Set RUN_LIVE_API_TESTS=1 to run live network smoke tests" unless ENV["RUN_LIVE_API_TESTS"] == "1"

    client = TheFaceReport::Client.new
    styles = client.face_shape_styles("oval", category: "eyewear")
    assert_equal "oval", styles["shape"]
    assert styles["eyewear"]["best"].is_a?(Array)

    stats = client.face_shape_stats
    assert_equal 2_048_842, stats["totalAnalyses"]
    assert_equal 6, stats["shapes"].length
  end
end

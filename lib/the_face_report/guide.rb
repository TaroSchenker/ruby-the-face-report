# frozen_string_literal: true

require "json"

module TheFaceReport
  module Guide
    DATA_PATH = File.expand_path("data/style-finder-data.json", __dir__)
    SHAPES = %w[oval round square heart diamond oblong].freeze
    KEY_PATTERN = /\A[0-2]{4}\z/.freeze

    def self.raw_data
      @raw_data ||= JSON.parse(File.read(DATA_PATH, encoding: "UTF-8")).freeze
    end

    def self.questions
      raw_data["questions"]
    end

    def self.guide_urls(slug)
      {
        "eyewear" => "https://thefacereport.com/guides/glasses-for-#{slug}-face",
        "hairstyles" => "https://thefacereport.com/guides/#{slug}-face-hairstyles",
        "beards" => "https://thefacereport.com/guides/beard-styles-face-shape",
        "tool" => "https://thefacereport.com/tools/face-shape"
      }
    end

    def self.shapes
      SHAPES.map { |slug| lookup(slug) }
    end

    def self.lookup(shape)
      clean = shape.to_s.strip.downcase
      return nil unless SHAPES.include?(clean)

      entry = raw_data["styles"][clean]
      stat = Dataset.for_shape(clean)
      entry.merge(
        "share" => {
          "percent" => stat[:share_percent],
          "analyses" => stat[:analyses]
        },
        "guides" => guide_urls(clean)
      )
    end

    def self.lookup!(shape)
      result = lookup(shape)
      return result if result

      raise ArgumentError, "Unknown face shape: #{shape.inspect}. Valid shapes: #{SHAPES.join(', ')}"
    end

    def self.eyewear(shape)
      lookup!(shape)["eyewear"]
    end

    def self.hairstyles(shape)
      lookup!(shape)["hairstyles"]
    end

    def self.beards(shape)
      lookup!(shape)["beards"]
    end

    def self.classify_key(key)
      clean = key.to_s.strip
      unless clean.match?(KEY_PATTERN)
        raise ArgumentError, "key must be a 4-digit string with digits 0, 1, or 2 (got #{key.inspect})"
      end

      classify(
        face_length: clean[0].to_i,
        forehead: clean[1].to_i,
        jaw_width: clean[2].to_i,
        jawline: clean[3].to_i
      )
    end

    def self.classify(face_length:, forehead:, jaw_width:, jawline:)
      fl = validate_index(:face_length, face_length)
      fh = validate_index(:forehead, forehead)
      jw = validate_index(:jaw_width, jaw_width)
      jl = validate_index(:jawline, jawline)

      key = "#{fl}#{fh}#{jw}#{jl}"
      matched = raw_data["outcomes"][key]
      primary = lookup(matched[0])
      secondary = matched[1] ? lookup(matched[1]) : nil

      {
        key: key,
        answers: {
          face_length: fl,
          forehead: fh,
          jaw_width: jw,
          jawline: jl
        },
        matched_shapes: matched.dup,
        primary: primary,
        secondary: secondary
      }
    end

    def self.validate_index(name, value)
      if value.is_a?(TrueClass) || value.is_a?(FalseClass)
        raise ArgumentError, "#{name} must be an integer 0, 1, or 2"
      end

      num = Integer(value)
      unless [0, 1, 2].include?(num)
        raise ArgumentError, "#{name} must be 0, 1, or 2 (got #{num})"
      end

      num
    rescue TypeError, ArgumentError
      raise ArgumentError, "#{name} must be 0, 1, or 2 (got #{value.inspect})"
    end
    private_class_method :validate_index
  end
end

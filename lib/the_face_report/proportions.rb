# frozen_string_literal: true

module TheFaceReport
  module Proportions
    JAWLINE_INDEX = {
      "rounded" => 0,
      "in_between" => 1,
      "angular" => 2
    }.freeze

    def self.ratios(face_length:, cheekbone_width:, forehead_width:, jaw_width:)
      fl = positive_float(:face_length, face_length)
      cw = positive_float(:cheekbone_width, cheekbone_width)
      fw = positive_float(:forehead_width, forehead_width)
      jw = positive_float(:jaw_width, jaw_width)

      zones = {
        "forehead" => fw,
        "cheekbones" => cw,
        "jaw" => jw
      }
      widest = zones.max_by { |_name, val| val }.first

      {
        length_to_width: (fl / cw).round(4),
        forehead_to_cheekbone: (fw / cw).round(4),
        jaw_to_cheekbone: (jw / cw).round(4),
        forehead_to_jaw: (fw / jw).round(4),
        widest_zone: widest
      }
    end

    def self.facial_thirds(upper:, middle:, lower:)
      u = positive_float(:upper, upper)
      m = positive_float(:middle, middle)
      l = positive_float(:lower, lower)
      total = u + m + l

      upper_pct = (u / total * 100.0).round(2)
      middle_pct = (m / total * 100.0).round(2)
      lower_pct = (l / total * 100.0).round(2)
      ideal = 100.0 / 3.0
      max_dev = [upper_pct, middle_pct, lower_pct].map { |p| (p - ideal).abs }.max.round(2)

      {
        total: total.round(4),
        upper_pct: upper_pct,
        middle_pct: middle_pct,
        lower_pct: lower_pct,
        max_deviation_from_equal_pct: max_dev
      }
    end

    def self.suggest_shape(face_length:, cheekbone_width:, forehead_width:, jaw_width:, jawline: :in_between)
      r = ratios(
        face_length: face_length,
        cheekbone_width: cheekbone_width,
        forehead_width: forehead_width,
        jaw_width: jaw_width
      )

      jaw_key = jawline.to_s.strip.downcase.tr(" -", "_")
      unless JAWLINE_INDEX.key?(jaw_key)
        raise ArgumentError, "jawline must be one of #{JAWLINE_INDEX.keys.join(', ')} (got #{jawline.inspect})"
      end

      fl_idx = if r[:length_to_width] < 1.15
                 0
               elsif r[:length_to_width] < 1.42
                 1
               else
                 2
               end

      fh_idx = if r[:forehead_to_cheekbone] < 0.88
                 0
               elsif r[:forehead_to_cheekbone] < 0.98
                 1
               else
                 2
               end

      jw_idx = if r[:jaw_to_cheekbone] >= 0.88
                 0
               elsif r[:jaw_to_cheekbone] >= 0.76
                 1
               else
                 2
               end

      classification = Guide.classify(
        face_length: fl_idx,
        forehead: fh_idx,
        jaw_width: jw_idx,
        jawline: JAWLINE_INDEX[jaw_key]
      )

      classification.merge(ratios: r)
    end

    def self.positive_float(name, value)
      if value.is_a?(TrueClass) || value.is_a?(FalseClass)
        raise ArgumentError, "#{name} must be a positive finite number"
      end

      num = Float(value)
      unless num.finite? && num > 0.0
        raise ArgumentError, "#{name} must be > 0 (got #{value.inspect})"
      end

      num
    rescue TypeError, ArgumentError
      raise ArgumentError, "#{name} must be a positive finite number (got #{value.inspect})"
    end
    private_class_method :positive_float
  end
end

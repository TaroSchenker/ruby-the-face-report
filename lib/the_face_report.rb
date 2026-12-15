# frozen_string_literal: true

require_relative "the_face_report/version"
require_relative "the_face_report/dataset"
require_relative "the_face_report/guide"
require_relative "the_face_report/proportions"
require_relative "the_face_report/client"

module TheFaceReport
  def self.shapes
    Guide.shapes
  end

  def self.lookup(shape)
    Guide.lookup(shape)
  end

  def self.classify(face_length:, forehead:, jaw_width:, jawline:)
    Guide.classify(
      face_length: face_length,
      forehead: forehead,
      jaw_width: jaw_width,
      jawline: jawline
    )
  end

  def self.ratios(face_length:, cheekbone_width:, forehead_width:, jaw_width:)
    Proportions.ratios(
      face_length: face_length,
      cheekbone_width: cheekbone_width,
      forehead_width: forehead_width,
      jaw_width: jaw_width
    )
  end

  def self.stats
    Dataset.summary
  end
end

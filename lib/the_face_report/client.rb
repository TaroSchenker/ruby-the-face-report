# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

module TheFaceReport
  class APIError < StandardError
    attr_reader :status

    def initialize(message, status: nil)
      super(message)
      @status = status
    end
  end

  class Client
    DEFAULT_BASE_URL = "https://thefacereport.com/api/v1"
    VALID_SHAPES = %w[oval round square heart diamond oblong].freeze
    VALID_CATEGORIES = %w[all eyewear hairstyles beards].freeze

    def initialize(base_url: DEFAULT_BASE_URL, open_timeout: 5, read_timeout: 5)
      @base_url     = base_url.to_s.chomp("/")
      @open_timeout = open_timeout
      @read_timeout = read_timeout
    end

    def face_shape_styles(shape, category: "all")
      clean_shape = shape.to_s.strip.downcase
      unless VALID_SHAPES.include?(clean_shape)
        raise ArgumentError, "invalid shape #{shape.inspect}; valid shapes: #{VALID_SHAPES.join(', ')}"
      end

      clean_cat = category.to_s.strip.downcase
      unless VALID_CATEGORIES.include?(clean_cat)
        raise ArgumentError, "invalid category #{category.inspect}; valid categories: #{VALID_CATEGORIES.join(', ')}"
      end

      params = { "shape" => clean_shape }
      params["category"] = clean_cat unless clean_cat == "all"
      get_json("/face-shape-styles", params)
    end

    def face_shape_stats
      get_json("/face-shape-stats")
    end

    private

    def get_json(path, params = {})
      uri = URI("#{@base_url}#{path}")
      uri.query = URI.encode_www_form(params) unless params.empty?

      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl      = (uri.scheme == "https")
      http.open_timeout = @open_timeout
      http.read_timeout = @read_timeout

      req = Net::HTTP::Get.new(uri)
      req["Accept"]     = "application/json"
      req["User-Agent"] = "the_face_report-ruby/#{VERSION} (https://thefacereport.com)"

      res = http.request(req)
      unless res.is_a?(Net::HTTPSuccess)
        raise APIError.new("HTTP #{res.code}: #{res.body}", status: res.code.to_i)
      end

      JSON.parse(res.body)
    end
  end
end

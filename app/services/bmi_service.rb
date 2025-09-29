# frozen_string_literal: true
require 'net/http'
require 'uri'
require 'json'

class BmiService
  Response = Struct.new(:success?, :data, :error)

  API_BASE_URL = "https://bmicalculatorapi.vercel.app/api/bmi"

  def self.calculate(patient)
    uri = URI("#{API_BASE_URL}/#{patient.weight}/#{patient.height / 100.0}")
    req = Net::HTTP::Get.new(uri)

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https") do |http|
      http.request(req)
    end

    if response.is_a?(Net::HTTPSuccess)
      data = JSON.parse(response.body)
      Response.new(true, data, nil)
    else
      Response.new(false, nil, "API error: #{response.code} #{response.message}")
    end
  rescue StandardError => e
    Rails.logger.error("BmiCalculatorService error: #{e.message}")
    Response.new(false, nil, "Unexpected error")
  end
end

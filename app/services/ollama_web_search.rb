# app/services/ollama_web_search.rb
require 'net/http'
require 'uri'
require 'json'

class OllamaWebSearch
  ENDPOINT = 'https://ollama.com/api/web_search'.freeze

  def initialize
    @api_key = ENV['OLLAMA_API_KEY']
    raise "OLLAMA_API_KEY missing in ENV" unless @api_key
  end

  def search(query, max_results: 5)
    uri = URI(ENDPOINT)
    request = Net::HTTP::Post.new(uri)
    request['Authorization'] = "Bearer #{@api_key}"
    request['Content-Type'] = 'application/json'
    request.body = { query: query, max_results: max_results }.to_json

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    if response.is_a?(Net::HTTPSuccess)
      JSON.parse(response.body)['results'] || []
    else
      Rails.logger.error "Ollama web search error: #{response.code} #{response.body}"
      []
    end
  rescue => e
    Rails.logger.error "Ollama exception: #{e.message}"
    []
  end

  # Extract clean price/change from results
  def extract_price(query, results)
    text = results.map { |r| "#{r['title']} #{r['content']}" }.join(" ").downcase

    case query.downcase
    when /nvda/
      if text =~ /\$?(\d+(?:\.\d+)?)/
        price = $1
        change = text =~ /up\s+([\d\.]+)%/ ? "↑#{$1}%" : (text =~ /down\s+([\d\.]+)%/ ? "↓#{$1}%" : "")
        "NVDA: $#{price} #{change}".strip
      else
        "NVDA: Data unavailable"
      end
    when /bitcoin/
      if text =~ /\$((\d+,?)+(\.\d+)?)/ || text =~ /(\d+(?:\.\d+)?)/
        "BTC: $#{$1 || $2}"
      else
        "BTC: Data unavailable"
      end
    when /s&p 500/
      if text =~ /(\d{1,3}(?:,\d{3})+(?:\.\d+)?)/
        value = $1
        change = text =~ /\+([\d\.]+)%/ ? "+#{$1}%" : (text =~ /\-([\d\.]+)%/ ? "-#{$1}%" : "")
        "S&P 500: #{value} #{change}".strip
      else
        "S&P 500: Data unavailable"
      end
    when /10-year treasury/
      if text =~ /(\d+\.\d+)%/
        "10-Year Yield: #{$1}%"
      else
        "10-Year Yield: Data unavailable"
      end
    else
      results.first&.dig('content')&.split('.')&.first || "No data"
    end
  end

  def market_briefing
    queries = [
      "NVDA stock price today",
      "Bitcoin price USD today",
      "S&P 500 index value today",
      "US 10 year treasury yield today"
    ]

    briefings = queries.map do |q|
      results = search(q, max_results: 4)
      extract_price(q, results)
    end

    briefings.join(" • ")
  end
end
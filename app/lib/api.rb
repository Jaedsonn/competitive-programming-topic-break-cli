# frozen_string_literal: true

require 'httparty'
require 'json'

class Api
  # Raised when the request fails to reach the API or the API returns a non-success status.
  class RequestError < StandardError; end

  def initialize(api_key)
    @api_key = api_key
  end

  def send_request(file)
    url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash:generateContent'
    headers = {
      'Content-Type' => 'application/json',
      'x-goog-api-key' => @api_key
    }
    payload = JSON.generate(build_payload(file))

    response = HTTParty.post(url, headers: headers, body: payload)

    raise RequestError, "API returned HTTP #{response.code}: #{response.body}" unless response.success?

    response
  rescue HTTParty::Error, SocketError, Timeout::Error, Errno::ECONNREFUSED, Errno::ECONNRESET => e
    raise RequestError, "network error: #{e.message}"
  end

  private

  def build_payload(file)
    {
      "contents": [
        {
          "parts": [
            { "text": "You are a helpful assistant for categorizing code files of competitive programing in topics. The topics are: arrays, binary search, bit manipulation, breadth first search, depth first search, dynamic programming, greedy algorithms, hash tables, heaps, linked lists, math, queues, recursion, sorting algorithms, stacks, strings and trees. The file content has the code solution of a problem and you need to categorize it in one of the topics. The file content is delimited by triple backticks. The file name is #{file[:name]}. The file content is: ```#{file[:content]}```. Respond with ONLY the single most fitting topic, exactly as written in the list above, in lowercase, with no markdown, punctuation, explanation, or any other text." }
          ]
        }
      ]
    }
  end
end

# frozen_string_literal: true

require 'httparty'
require 'dotenv/load'
require 'optparse'
require_relative 'lib/file_scrapper'
require_relative 'lib/api'
require_relative 'lib/file_management'

class App
  # Raised when the API response can't be parsed or the returned category is not recognized.
  class ResponseError < StandardError; end

  # The valid topics, normalized to the folder-name form the model is asked to return.
  TOPICS = %w[
    arrays binary_search bit_manipulation breadth_first_search depth_first_search
    dynamic_programming greedy_algorithms hash_tables heaps linked_lists math
    queues recursion sorting_algorithms stacks strings trees
  ].freeze

  def initialize(api_key, folder_path)
    @api_key = api_key
    @folder_path = folder_path
    @api = Api.new(@api_key)
    @files = Scrapper.new(@folder_path).scrap_files
    populate_queue
  end

  def run
    total = @queue.size
    if total.zero?
      puts "No .cpp files to categorize in '#{@folder_path}'."
      return
    end

    failures = []
    flag = 0
    until @queue.empty?
      flag += 1
      @file = @queue.pop
      puts "Processing file #{flag}/#{total}: #{@file[:name]}"

      begin
        response = @api.send_request(@file)
        category = extract_category(response.body)
        move_to_folder(category)
        puts "  -> categorized as '#{category}'"
      rescue Api::RequestError, ResponseError => e
        warn "  ! skipped '#{@file[:name]}': #{e.message}"
        failures << @file[:name]
      end
    end

    report(total, failures)
  end

  private

  def populate_queue
    @queue = Queue.new
    @files.each { |file| @queue.push(file) }
  end

  def extract_category(body)
    text = JSON.parse(body).dig('candidates', 0, 'content', 'parts', 0, 'text')
    raise ResponseError, "unexpected response shape: #{body}" if text.nil? || text.strip.empty?

    category = text.strip.downcase.split.join('_')
    raise ResponseError, "model returned unknown category '#{category}'" unless TOPICS.include?(category)

    category
  rescue JSON::ParserError => e
    raise ResponseError, "invalid JSON in response: #{e.message}"
  end

  def move_to_folder(category)
    new_folder_path = File.join(@folder_path, category)
    old_filer_path = File.join(@folder_path, "#{@file[:name]}.cpp")
    FileManagement.new(@folder_path, new_folder_path, old_filer_path)
  end

  def report(total, failures)
    succeeded = total - failures.size
    puts "\nDone. #{succeeded}/#{total} file(s) categorized."
    return if failures.empty?

    puts "Failed (#{failures.size}): #{failures.join(', ')}"
    puts 'These files were left in place — re-run to retry them.'
  end
end

def parse_options(argv)
  options = {}
  parser = OptionParser.new do |opts|
    opts.banner = 'Usage: ruby app/app.rb [options] <folder_path>'

    opts.on('-pPATH', '--path=PATH', 'Folder containing the .cpp files to categorize') do |path|
      options[:folder_path] = path
    end

    opts.on('-kKEY', '--api-key=KEY', 'Gemini API key (defaults to API_KEY env var)') do |key|
      options[:api_key] = key
    end

    opts.on('-h', '--help', 'Show this help message') do
      puts opts
      exit
    end
  end

  parser.parse!(argv)

  # Allow the folder to be passed as a plain positional argument too.
  options[:folder_path] ||= argv.shift
  options[:api_key] ||= ENV['API_KEY']

  abort "Error: no folder path provided.\n\n#{parser}" if options[:folder_path].nil? || options[:folder_path].empty?

  abort "Error: folder '#{options[:folder_path]}' does not exist." unless Dir.exist?(options[:folder_path])

  if options[:api_key].nil? || options[:api_key].empty?
    abort 'Error: no API key provided. Pass --api-key or set the API_KEY env var.'
  end

  options
end

if __FILE__ == $PROGRAM_NAME
  options = parse_options(ARGV)
  App.new(options[:api_key], options[:folder_path]).run
end

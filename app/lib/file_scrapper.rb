# frozen_string_literal: true

class Scrapper
  def initialize(folder_path)
    @folder_path = folder_path
    initialize_folder
  end

  def scrap_files
    files = @dir.entries.select { |entry| entry.end_with?('.cpp') }
    files.map do |file|
      files_instance = File.new("#{@folder_path}/#{file}", 'r')
      {
        name: file.split('.').first,
        content: files_instance.read
      }
    end
  end

  private

  def initialize_folder
    raise "Folder path #{@folder_path} does not exist" unless Dir.exist?(@folder_path)

    @dir = Dir.new(@folder_path)
  rescue StandardError => e
    puts "Error initializing folder: #{e.message}"
  end
end

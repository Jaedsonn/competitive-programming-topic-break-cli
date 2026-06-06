# frozen_string_literal: true

class FileManagement
  def initialize(folder_path, new_folder_path, file_path)
    @folder_path = folder_path
    @new_folder_path = new_folder_path
    @file_path = file_path
    initialize_folder
    create_new_folder_if_not_exists
    move_file_to_new_folder
  end

  private

  def initialize_folder
    raise "Folder path #{@folder_path} does not exist" unless Dir.exist?(@folder_path)

    @dir = Dir.new(@folder_path)
  rescue StandardError => e
    puts "Error initializing folder: #{e.message}"
  end

  def create_new_folder_if_not_exists
    return if Dir.exist?(@new_folder_path)

    Dir.mkdir(@new_folder_path)
  rescue StandardError => e
    puts "Error creating new folder: #{e.message}"
  end

  def move_file_to_new_folder
    file_name = File.basename(@file_path)
    new_file_path = File.join(@new_folder_path, file_name)

    File.rename(@file_path, new_file_path)
  rescue StandardError => e
    puts "Error moving file: #{e.message}"
  end
end

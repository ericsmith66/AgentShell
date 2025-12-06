# frozen_string_literal: true

module Agents
  module CoderAgent
    class FileWriter
      def self.write(blocks)
        blocks.each do |path, content|
          full_path = File.expand_path(path)
          FileUtils.mkdir_p(File.dirname(full_path))
          File.write(full_path, content + "\n")
          Logger.log "Saved #{path}"
          system("git add #{full_path.shellescape} 2>/dev/null")
        end
      end
    end
  end
end
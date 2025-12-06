# frozen_string_literal: true

module Agents
  module CoderAgent
    class GitManager
      def self.stage_files(paths)
        paths.each do |path|
          system("git add #{path.shellescape} 2>/dev/null")
        end
      end

      def self.commit(message)
        system("git commit -m #{message.shellescape} || true")
      end

      def self.revert_staged
        system("git restore --staged . 2>/dev/null")
        system("git restore . 2>/dev/null")
      end

      def self.status
        `git status --porcelain`
      end
    end
  end
end
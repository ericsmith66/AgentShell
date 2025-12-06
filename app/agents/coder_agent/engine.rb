# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'json'
require_relative 'file_writer'
require_relative 'test_runner'
require_relative 'logger'
require_relative 'git_manager'

module Agents
  module CoderAgent
    class Engine
      def initialize(prd_filename)
        @prd_filename = prd_filename
        @prd_path = "knowledge_base/features/#{prd_filename}"
      end

      def run
        Logger.start(@prd_filename)
        load_prd_prd        # ← fixed: was "load_prd"
        generate_code
        write_files
        run_migrations
        run_tests
        commit_if_green
      end

      private

      def load_prd_prd
        unless File.exist?(@prd_path)
          Logger.log "PRD not found: #{@prd_path}"
          exit 1
        end

        @prd_content = File.read(@prd_path)
        @title = @prd_content.lines.first&.strip || @prd_filename
        Logger.log "\nImplementing PRD: #{@title}"
        Logger.log "=" * 80
      end

      def generate_code
        prompt = File.read("config/agent_prompts/coder_system.txt")
                     .gsub("{{PRD_CONTENT}}", @prd_content)

        @response = ollama(prompt)

        # THIS IS THE MISSING PART — ADD THIS
        @blocks = []
        @response.scan(/SAVE TO:\s*(.+?)\n```[a-z]*\n(.*?)\n```/ms) do |path, content|
          @blocks << [path.strip, content.strip]
        end

        if @blocks.empty?
          Logger.log "No SAVE TO blocks found — agent failed"
          exit 1
        end
      end

      def write_files
        FileWriter.write(@blocks)
        GitManager.stage_files(@blocks.map(&:first))
      end

      def run_migrations
        Logger.log "\nRunning migrations..."
        system("bin/rails db:migrate")
      end

      def run_tests
        @test_output, @test_status = TestRunner.run
      end

      def commit_if_green
        if @test_status.success? && @test_output.include?("0 failures")
          GitManager.commit("coder_agent: #{@prd_filename} – green")
          Logger.log "SUCCESS"
        else
          GitManager.revert_staged
          Logger.log "TESTS FAILED — changes reverted"
          exit 1
        end
      end

      def ollama(prompt)
        payload = {
          model: "llama3.1:70b",
          prompt: prompt,
          stream: false,
          temperature: 0.1
        }.to_json

        cmd = "curl -s http://localhost:11434/api/generate -d #{payload.shellescape}"
        result = `#{cmd}`
        JSON.parse(result)["response"]
      rescue => e
        Logger.log "Ollama error: #{e.message}"
        exit 1
      end
    end
  end
end
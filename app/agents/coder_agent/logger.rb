# frozen_string_literal: true

module Agents
  module CoderAgent
    class Logger
      def self.start(prd_filename)
        timestamp = Time.now.strftime("%Y%m%d-%H%M%S")
        log_dir = Rails.root.join("agent_logs")
        FileUtils.mkdir_p(log_dir)
        @log_file = log_dir.join("run-#{timestamp}-#{File.basename(prd_filename)}.log")
        log "RUN STARTED: #{Time.now}"
        log "PRD: #{prd_filename}"
        log "-" * 50
      end

      def self.log(message)
        puts message
        File.open(@log_file, "a") { |f| f.puts "[#{Time.now.strftime("%H:%M:%S")}] #{message}" } if @log_file
      end

      def self.finish(success:)
        status = success ? "SUCCESS" : "FAILED"
        log "=" * 50
        log "RUN #{status}: #{Time.now}"
        log "Log saved to: #{@log_file}"
      end
    end
  end
end
# frozen_string_literal: true

module Agents
  module CoderAgent
    class TestRunner
      def self.run
        Logger.log "\nRunning test suite..."
        output, status = Open3.capture2e("bin/rails test")
        Logger.log output
        [output, status]
      end
    end
  end
end
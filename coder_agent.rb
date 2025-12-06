#!/usr/bin/env ruby
# frozen_string_literal: true

require_relative 'config/environment'

# Load the engine — this works
require File.expand_path('app/agents/coder_agent/engine.rb', __dir__)

if ARGV.empty?
  Logger.log "Usage: ./coder_agent.rb <prd-file.md>"
  exit 1
end

Agents::CoderAgent::Engine.new(ARGV[0]).run
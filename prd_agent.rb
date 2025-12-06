#!/usr/bin/env ruby
# frozen_string_literal: true

require 'fileutils'
require 'json'
require 'shellwords'

FEATURE_DIR = "knowledge_base/features"
FileUtils.mkdir_p(FEATURE_DIR)

def ollama(prompt)
  payload = {
    model: "llama3.1:70b",
    prompt: prompt,
    stream: false,
    temperature: 0.3
  }

  json_payload = payload.to_json
  cmd = "curl -s http://localhost:11434/api/generate -d " + Shellwords.escape(json_payload)
  result = `#{cmd}`
  JSON.parse(result)["response"]
rescue => e
  puts "Ollama error: #{e.message}"
  exit 1
end

puts "\nPRD Agent ready – what tiny feature do we need?"
puts "(type 'quit' to exit)\n"

loop do
  print "> "
  input = gets&.chomp&.strip
  break if input.nil? || input.downcase == "quit"

  next_num = (Dir["#{FEATURE_DIR}/*.md"].map { |f| File.basename(f)[/\d+/].to_i }.max || 0) + 1
  filename = format("%02d-feature.md", next_num)
  path = File.join(FEATURE_DIR, filename)

  user_prompt = <<~TXT
    Write ONE atomic PRD for: "#{input}"

    Use this exact format and respond with exactly one SAVE TO block:

    SAVE TO: #{path}
    ```markdown
    # Greeting Model

    **Status**: ready

    ### Goal
    Store a simple greeting message.

    ### Functional Requirements
    - Model: Greeting with message:text
    - Validation: message required
    - Test: fails when message is blank

    ### Files
    - app/models/greeting.rb
    - db/migrate/*_create_greetings.rb
    - test/models/greeting_test.rb
TXT
  print "Generating PRD..."
  response = ollama(user_prompt)  # ← ONLY ONCE
  puts " done"
  # Save and commit — INSIDE the loop
  content = nil
  if response.include?("```markdown")
    content = response[/```markdown\n(.*?)\n```/m, 1]
  end
  if content
    File.write(path, content.strip + "\n")
    system("git add #{path.shellescape}")
    system("git commit -m 'prd: #{input[0..50]}' || true")
    puts "PRD saved and committed: #{filename}"
  else
    puts "Warning: No markdown block found"
  end
  puts "\n--- Model Response ---\n#{response}\n"
end
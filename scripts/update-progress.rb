#!/usr/bin/env ruby
# frozen_string_literal: true

# Counts the scenes in each chapter that are written, and writes "scenes" and
# "written" to _data/chapters.yml. The chapters page shows one box per scene:
# filled when the scene has more than WRITTEN_WORDS words.
#
# Usage:  ruby scripts/update-progress.rb

require "yaml"
require_relative "build-site"

WRITTEN_WORDS = 500
DATA_FILE = File.join(ROOT, "_data", "chapters.yml")

# The same word rule as _plugins/chapter_word_count.rb, without Liquid.
WORD = /[[:alnum:]]+(?:['’-][[:alnum:]]+)*/

def count_words(text)
  body = text.gsub(/^[ \t]*\#{1,6}[ \t].*$/, " ") # headings
  body = body.gsub(/<!--.*?-->/m, " ")            # HTML comments
  body = body.gsub(/\{%.*?%\}/m, " ")             # Liquid tags
  body = body.gsub(/\{\{.*?\}\}/m, " ")           # Liquid output
  body = body.gsub(/<[^>]+>/, " ")                # HTML tags
  body.scan(WORD).size
end

# The header is the comment block before "chapters:", kept as it is.
def header_lines(path)
  File.readlines(path, encoding: "UTF-8").take_while { |line| !line.start_with?("chapters:") }
end

def write_data(entries)
  lines = header_lines(DATA_FILE) + ["chapters:\n"]
  entries.each do |entry|
    entry.each_with_index do |(key, value), index|
      prefix = index.zero? ? "  - " : "    "
      lines << "#{prefix}#{key}: #{value}\n"
    end
  end
  File.write(DATA_FILE, lines.join)
end

def main
  entries = YAML.load_file(DATA_FILE).fetch("chapters")
  total = 0
  written_total = 0

  entries.each do |entry|
    folder = entry.fetch("folder")
    scenes = scene_files(File.join(MANUSCRIPT, folder))
    written = scenes.count { |file| count_words(File.read(file, encoding: "UTF-8")) > WRITTEN_WORDS }

    entry.delete("words")
    entry.delete("percent")
    entry.delete("scenes")
    entry.delete("written")
    entry["scenes"] = scenes.size
    entry["written"] = written
    total += scenes.size
    written_total += written

    puts format("%-14s %d of %d scenes written", folder, written, scenes.size)
  end

  puts "Book: #{written_total} of #{total} scenes written"
  write_data(entries)
  puts "Wrote #{DATA_FILE}"
end

main if $PROGRAM_NAME == __FILE__

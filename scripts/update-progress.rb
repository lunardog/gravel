#!/usr/bin/env ruby
# frozen_string_literal: true

# Counts the words in each chapter and writes "words" and "percent" to
# _data/chapters.yml, which the chapters page reads for its progress bars.
#
# A chapter's text is its scene files merged in reading order, the same prose
# that build-site.rb puts in the chapter page. Percent is linear to TARGET_WORDS
# and stops at 100. The book's percent is the total of the chapters' counted
# words over the total target, so one chapter at 3,500 words and the rest at
# zero gives 1/17 of the book.
#
# Usage:  ruby scripts/update-progress.rb

require "yaml"
require_relative "build-site"

TARGET_WORDS = 3500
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

def chapter_text(folder)
  scene_files(File.join(MANUSCRIPT, folder))
    .map { |file| File.read(file, encoding: "UTF-8").strip }
    .join("\n\n")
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
  counted = 0

  entries.each do |entry|
    folder = entry.fetch("folder")
    words = count_words(chapter_text(folder))
    percent = [(words * 100) / TARGET_WORDS, 100].min

    entry.delete("words")
    entry.delete("percent")
    entry["words"] = words
    entry["percent"] = percent
    counted += [words, TARGET_WORDS].min

    puts format("%-14s %6d words  %3d%%", folder, words, percent)
  end

  total = entries.size * TARGET_WORDS
  puts format("Book: %d%% written (%d of %d target words)", (counted * 100) / total, counted, total)

  write_data(entries)
  puts "Wrote #{DATA_FILE}"
end

main if $PROGRAM_NAME == __FILE__

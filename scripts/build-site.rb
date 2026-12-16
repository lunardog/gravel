#!/usr/bin/env ruby
# frozen_string_literal: true

# Builds the Gravel Runs site from the cyberkitty manuscript.
#
#   manuscript/NN-chapter/   scene files (prose only), chapter.md, and notes
#   _data/chapters.yml       chapter order, part, title status, published flag
#
# The script copies the site into a temporary folder, writes the chapter pages
# that the Jekyll layouts expect (chapters/Ch NN - Title.md, with front matter),
# adds front matter to the notes that become pages, and runs `jekyll build`
# there. The repository gets no generated files; the site goes to _site/.
#
# Usage (once: bundle install):  ruby scripts/build-site.rb

require "yaml"
require "fileutils"
require "tmpdir"

ROOT = File.expand_path("..", __dir__)
MANUSCRIPT = File.join(ROOT, "manuscript")

# What the site is built from. Everything else in the repository (the book
# files, cyberkitty's notebook and sidecars, git, this script) stays out of the
# build, so it cannot be published by accident.
SITE_FILES = %w[
  _config.yml _data _includes _layouts _plugins css img
  Gemfile Gemfile.lock index.html chapters.html characters.html license.md
].freeze

def slugify(text)
  text.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-|-\z/, "")
end

# The first line of a Markdown file, without its leading "# ".
def read_title(path)
  File.foreach(path).first.to_s.sub(/\A#\s*/, "").strip
end

# Scene files are the .md files in a chapter folder, except chapter.md and notes.
def scene_files(dir)
  Dir.glob(File.join(dir, "*.md"))
     .reject { |file| file.end_with?("chapter.md", ".notes.md") }
     .sort
end

def front_matter(data)
  "---\n#{data.to_yaml.sub(/\A---\n/, "")}---\n"
end

def write_chapters(stage, entries)
  dir = File.join(stage, "chapters")
  FileUtils.mkdir_p(dir)

  entries.each do |entry|
    folder = entry.fetch("folder")
    number = folder[/\A\d+/].to_i
    source = File.join(MANUSCRIPT, folder)
    title = read_title(File.join(source, "chapter.md"))
    scenes = scene_files(source)
    abort "No scene files in manuscript/#{folder}" if scenes.empty?

    data = {
      "layout" => "ebook",
      "permalink" => format("/chapters/ch-%02d-%s/", number, slugify(title)),
      "chapter" => number,
      "title" => title,
      "part" => entry.fetch("part"),
      "title_status" => entry.fetch("title_status")
    }
    data["published"] = false if entry["published"] == false

    body = scenes.map { |file| File.read(file).strip }.join("\n\n")
    page = front_matter(data) + "\n## Chapter #{number}: #{title}\n\n#{body}\n"
    File.write(File.join(dir, format("Ch %02d - %s.md", number, title)), page)
  end
end

# Notes with a page in the site: the outline, and each character.
def write_note_pages(stage)
  outline = File.join(stage, "outline.md")
  add_front_matter(outline, "layout" => "page", "title" => "Outline", "permalink" => "/outline/")

  # The file name is the character's name, as in the page title and URL.
  Dir.glob(File.join(stage, "notes", "characters", "*.md")).each do |path|
    title = File.basename(path, ".md")
    add_front_matter(path, "layout" => "page", "title" => title,
                           "permalink" => "/characters/#{slugify(title)}/")
  end
end

def add_front_matter(path, data)
  text = File.read(path)
  abort "#{path} already has front matter" if text.start_with?("---\n")
  File.write(path, front_matter(data) + "\n" + text)
end

def copy_site(stage)
  SITE_FILES.each do |name|
    source = File.join(ROOT, name)
    FileUtils.cp_r(source, stage) if File.exist?(source)
  end
  # Only the character notes are pages; the other notes stay out of the build.
  FileUtils.mkdir_p(File.join(stage, "notes"))
  FileUtils.cp_r(File.join(ROOT, "notes", "characters"), File.join(stage, "notes"))
  # The outline is the one planning note that is a page; it is copied to the stage root for write_note_pages.
  FileUtils.cp(File.join(ROOT, "notes", "outline.md"), File.join(stage, "outline.md"))
end

def build(stage)
  destination = File.join(ROOT, "_site")
  ok = system("bundle", "exec", "jekyll", "build", "--destination", destination, chdir: stage)
  abort "jekyll build failed" unless ok
  puts "Built #{destination}"
end

def main
  entries = YAML.load_file(File.join(ROOT, "_data", "chapters.yml")).fetch("chapters")
  Dir.mktmpdir("gravel-site-") do |stage|
    copy_site(stage)
    write_chapters(stage, entries)
    write_note_pages(stage)
    build(stage)
  end
end

main if $PROGRAM_NAME == __FILE__

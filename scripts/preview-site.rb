#!/usr/bin/env ruby
# frozen_string_literal: true

# Builds the site with scripts/build-site.rb, then serves _site/ at
# http://localhost:4000/gravel/ so the links match the production baseurl.
#
# The script watches the files the site is built from. When one changes, it
# rebuilds _site/; the browser then only needs a reload. A change in manuscript/
# also reruns scripts/update-progress.rb first, so the scene counts stay current.
# Watching uses a timed check of file times, so it needs no gems beyond the
# ones in the Gemfile.
#
# Usage (once: bundle install):  bundle exec ruby scripts/preview-site.rb
# Stop the server with Ctrl-C.

require "webrick"
require "tmpdir"
require_relative "build-site"

PORT = 4000
POLL_SECONDS = 1

# Folders and files the build reads. Changes elsewhere (the notebook, the bible,
# scripts) do not affect the site, so they are not watched. manuscript/ is the
# source for every chapter, and _data/ holds chapters.yml, which sets the order.
WATCHED_DIRS = %w[manuscript _data notes/characters css img _layouts _includes _plugins].freeze
WATCHED_FILES = %w[_config.yml index.html chapters.html characters.html notes/outline.md license.md].freeze

# Maps each watched file to its modification time and size.
def snapshot
  paths = WATCHED_DIRS.flat_map { |dir| Dir.glob(File.join(ROOT, dir, "**", "*")) }
  paths += WATCHED_FILES.map { |file| File.join(ROOT, file) }
  paths.each_with_object({}) do |path, state|
    next unless File.file?(path)

    stat = File.stat(path)
    state[path] = [stat.mtime, stat.size]
  end
end

# Runs as its own process: update-progress.rb defines a second main, which
# would clash with build-site.rb's. It rewrites _data/chapters.yml.
def update_progress
  puts "Updating scene counts..."
  warn "Scene count update failed" unless system(RbConfig.ruby, File.join(ROOT, "scripts", "update-progress.rb"))
end

def rebuild
  puts "Rebuilding..."
  main
rescue SystemExit, StandardError => e
  # A broken build (for example, a bad chapters.yml) should not stop the preview.
  warn "Build failed: #{e.message}"
end

# True when a changed file is under manuscript/.
def manuscript_changed?(before, after)
  prefix = File.join(MANUSCRIPT, "")
  (before.keys | after.keys).any? { |path| path.start_with?(prefix) && before[path] != after[path] }
end

def serve(site)
  Dir.mktmpdir("gravel-preview-") do |root|
    # The baseurl is /gravel, so the built site sits under a folder of that name.
    File.symlink(site, File.join(root, "gravel"))

    server = WEBrick::HTTPServer.new(DocumentRoot: root, Port: PORT, AccessLog: [], Logger: WEBrick::Log.new($stderr, WEBrick::Log::WARN))
    stopping = false
    trap("INT") do
      stopping = true
      server.shutdown
    end

    update_progress
    rebuild
    thread = Thread.new { server.start }
    puts "Serving #{site} at http://localhost:#{PORT}/gravel/ (Ctrl-C to stop)"
    puts "Watching for changes..."

    seen = snapshot
    until stopping
      sleep POLL_SECONDS
      current = snapshot
      next if current == seen

      update_progress if manuscript_changed?(seen, current)
      # Take the snapshot after the update, so its write to chapters.yml is not
      # seen as a new change (which would loop).
      seen = snapshot
      rebuild
    end
    thread.join
  end
end

if $PROGRAM_NAME == __FILE__
  serve(File.join(ROOT, "_site"))
end

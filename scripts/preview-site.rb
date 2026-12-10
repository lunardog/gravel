#!/usr/bin/env ruby
# frozen_string_literal: true

# Builds the site with scripts/build-site.rb, then serves _site/ at
# http://localhost:4000/gravel/ so the links match the production baseurl.
#
# The script watches the files the site is built from. When one changes, it
# rebuilds _site/; the browser then only needs a reload. Watching uses a timed
# check of file times, so it needs no gems beyond the ones in the Gemfile.
#
# Usage (once: bundle install):  bundle exec ruby scripts/preview-site.rb
# Stop the server with Ctrl-C.

require "webrick"
require "tmpdir"
require_relative "build-site"

PORT = 4000
POLL_SECONDS = 1

# Folders and files the build reads. Changes elsewhere (the notebook, the bible,
# scripts) do not affect the site, so they are not watched.
WATCHED_DIRS = %w[manuscript notes/characters css img _layouts _includes _plugins].freeze
WATCHED_FILES = %w[_config.yml chapters.yml index.html chapters.html characters.html outline.md license.md].freeze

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

def rebuild
  puts "Rebuilding..."
  main
rescue SystemExit, StandardError => e
  # A broken build (for example, a bad chapters.yml) should not stop the preview.
  warn "Build failed: #{e.message}"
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

    rebuild
    thread = Thread.new { server.start }
    puts "Serving #{site} at http://localhost:#{PORT}/gravel/ (Ctrl-C to stop)"
    puts "Watching for changes..."

    seen = snapshot
    until stopping
      sleep POLL_SECONDS
      current = snapshot
      next if current == seen

      seen = current
      rebuild
    end
    thread.join
  end
end

if $PROGRAM_NAME == __FILE__
  serve(File.join(ROOT, "_site"))
end

#!/usr/bin/env ruby
# frozen_string_literal: true

# Builds the site with scripts/build-site.rb, then serves _site/ at
# http://localhost:4000/gravel/ so the links match the production baseurl.
#
# Usage (once: bundle install):  bundle exec ruby scripts/preview-site.rb
# Stop the server with Ctrl-C.

require "webrick"
require "tmpdir"
require_relative "build-site"

PORT = 4000

def serve(site)
  Dir.mktmpdir("gravel-preview-") do |root|
    # The baseurl is /gravel, so the built site sits under a folder of that name.
    File.symlink(site, File.join(root, "gravel"))

    server = WEBrick::HTTPServer.new(DocumentRoot: root, Port: PORT, AccessLog: [], Logger: WEBrick::Log.new($stderr, WEBrick::Log::WARN))
    trap("INT") { server.shutdown }
    puts "Serving #{site} at http://localhost:#{PORT}/gravel/ (Ctrl-C to stop)"
    server.start
  end
end

if $PROGRAM_NAME == __FILE__
  main
  serve(File.join(ROOT, "_site"))
end

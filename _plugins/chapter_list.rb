# Builds the chapter list for chapters.html from the front matter of the
# files in chapters/, so there is no separate list to keep in sync.
#
# Sets site.data["chapters"] to a list of parts, in chapter order:
#   [{ "part" => "1: The City", "chapters" => [
#       { "number" => 1, "title" => "Gods", "url" => "/chapters/ch-01-gods/",
#         "public" => true }, ... ] }, ...]
#
# Chapters marked `published: false` are listed without a link, since Jekyll
# does not build them. They still appear here, with their metadata.
require "yaml"

module GravelsRun
  class ChapterList < Jekyll::Generator
    safe true

    def generate(site)
      chapters = Dir.glob(File.join(site.source, "chapters", "Ch *.md")).map do |path|
        front = GravelsRun::ChapterList.front_matter(File.read(path, encoding: "UTF-8"))
        {
          "number" => front["chapter"].to_i,
          "title" => front["title"].to_s,
          "part" => front["part"].to_s,
          "url" => front["permalink"].to_s,
          "public" => front["published"] != false
        }
      end

      parts = chapters.sort_by { |ch| ch["number"] }.chunk_while do |a, b|
        a["part"] == b["part"]
      end

      site.data["chapters"] = parts.map do |list|
        { "part" => list.first["part"], "chapters" => list }
      end
    end

    def self.front_matter(text)
      match = text.match(/\A---[ \t]*\n(.*?)\n---[ \t]*\n?/m)
      return {} unless match

      YAML.safe_load(match[1], permitted_classes: [Date, Time]) || {}
    end
  end
end

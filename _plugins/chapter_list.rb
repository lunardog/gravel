# Builds the chapter list for chapters.html from the front matter of the
# files in chapters/, so there is no separate list to keep in sync.
#
# Sets site.data["chapter_list"] to a list of parts, in chapter order:
#   [{ "part" => "1: The City", "chapters" => [
#       { "number" => 1, "title" => "Gods", "url" => "/chapters/ch-01-gods/",
#         "public" => true, "words" => 3500, "percent" => 100 }, ... ] }, ...]
#
# "words" and "percent" come from _data/chapters.yml (written by
# scripts/update-progress.rb); they are nil for a chapter without an entry.
#
# Chapters marked `published: false` are listed without a link, since Jekyll
# does not build them. They still appear here, with their metadata.
require "yaml"

module GravelsRun
  class ChapterList < Jekyll::Generator
    safe true

    def generate(site)
      progress = GravelsRun::ChapterList.progress_by_number(site.data["chapters"])

      chapters = Dir.glob(File.join(site.source, "chapters", "Ch *.md")).map do |path|
        front = GravelsRun::ChapterList.front_matter(File.read(path, encoding: "UTF-8"))
        number = front["chapter"].to_i
        entry = progress.fetch(number, {})
        {
          "number" => number,
          "title" => front["title"].to_s,
          "part" => front["part"].to_s,
          "url" => front["permalink"].to_s,
          "public" => front["published"] != false,
          "words" => entry["words"],
          "percent" => entry["percent"]
        }
      end

      parts = chapters.sort_by { |ch| ch["number"] }.chunk_while do |a, b|
        a["part"] == b["part"]
      end

      site.data["chapter_list"] = parts.map do |list|
        { "part" => list.first["part"], "chapters" => list }
      end
    end

    def self.front_matter(text)
      match = text.match(/\A---[ \t]*\n(.*?)\n---[ \t]*\n?/m)
      return {} unless match

      YAML.safe_load(match[1], permitted_classes: [Date, Time]) || {}
    end

    # Maps chapter number to its entry in _data/chapters.yml.
    def self.progress_by_number(data)
      Array(data && data["chapters"]).to_h do |entry|
        [entry["folder"].to_s[/\A\d+/].to_i, entry]
      end
    end
  end
end

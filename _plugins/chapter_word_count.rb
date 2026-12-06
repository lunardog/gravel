# Counts the words in a chapter's prose, for the chapter list.
#
#   {{ ch.number | chapter_word_count }}   => "1,234 words"
#
# The chapter file is found by its number in chapters/, so unfinished chapters
# (with `published: false`) get a count too.
# Front matter, headings (titles), HTML comments, Liquid tags, HTML tags and
# Markdown symbols are not counted. Returns nil when no chapter file matches
# or the count is zero, so the chapter list shows no count.
module GravelsRun
  module ChapterWordCount
    CHAPTER_DIRS = %w[chapters].freeze

    # A word is a run of letters or digits, with inner apostrophes or hyphens
    # ("Gravel's", "half-open"). Punctuation and Markdown symbols are skipped.
    WORD = /[[:alnum:]]+(?:['’-][[:alnum:]]+)*/

    def chapter_word_count(number)
      site = @context.registers[:site]
      path = GravelsRun::ChapterWordCount.find_file(site.source, number)
      return nil unless path

      count = GravelsRun::ChapterWordCount.count(File.read(path, encoding: "UTF-8"))
      return nil if count.zero?

      noun = count == 1 ? "word" : "words"
      "#{count.to_s.gsub(/(\d)(?=(\d{3})+\z)/, '\1,')} #{noun}"
    end

    def self.find_file(source, number)
      prefix = format("Ch %02d - ", number.to_i)

      CHAPTER_DIRS.each do |dir|
        folder = File.join(source, dir)
        next unless Dir.exist?(folder)

        name = Dir.children(folder).find do |file|
          file.start_with?(prefix) && file.end_with?(".md")
        end
        return File.join(folder, name) if name
      end

      nil
    end

    def self.count(markdown)
      body = markdown.sub(/\A---[ \t]*\n.*?\n---[ \t]*\n?/m, "") # front matter
      body = body.gsub(/^[ \t]*\#{1,6}[ \t].*$/, " ")            # headings (titles)
      body = body.gsub(/<!--.*?-->/m, " ")                       # HTML comments
      body = body.gsub(/\{%.*?%\}/m, " ")                        # Liquid tags
      body = body.gsub(/\{\{.*?\}\}/m, " ")                      # Liquid output
      body = body.gsub(/<[^>]+>/, " ")                           # HTML tags
      body.scan(WORD).size
    end
  end
end

Liquid::Template.register_filter(GravelsRun::ChapterWordCount)

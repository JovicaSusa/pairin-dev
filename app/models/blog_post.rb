# A blog post is a markdown file in content/blog/. A file there is live; drafts
# stay in docs/blog/ until they're moved in. The slug is the filename.
#
#   ---
#   title: What Is Pair Programming?
#   description: One or two sentences for search results and link previews.
#   date: 2026-11-24
#   updated: 2026-12-02   # optional
#   kind: mock_interviews # optional, a PairRequest::KINDS key for the in-post prompt
#   ---
#   Markdown body...
class BlogPost
  DIRECTORY = Rails.root.join("content/blog")
  FRONT_MATTER = /\A---\s*\n(?<yaml>.*?)\n---\s*\n(?<body>.*)\z/m

  attr_reader :slug, :title, :description, :date, :updated, :kind, :body

  class << self
    # Newest first. Read once per process in production, on every call
    # elsewhere so edits show up without a restart.
    def all
      return load_all unless Rails.env.production?

      @all ||= load_all
    end

    def find_by_slug(slug)
      all.find { |post| post.slug == slug }
    end

    def from_file(path)
      match = FRONT_MATTER.match(File.read(path))
      raise ArgumentError, "#{path} has no front matter" unless match

      data = YAML.safe_load(match[:yaml], permitted_classes: [ Date ])
      new(
        slug: File.basename(path, ".md"),
        title: data.fetch("title"),
        description: data.fetch("description"),
        date: data.fetch("date"),
        updated: data["updated"],
        kind: data["kind"],
        body: match[:body]
      )
    end

    private

    def load_all
      Dir[DIRECTORY.join("*.md")].map { |path| from_file(path) }.sort_by(&:date).reverse
    end
  end

  def initialize(slug:, title:, description:, date:, body:, updated: nil, kind: nil)
    raise ArgumentError, "#{slug}: unknown kind #{kind.inspect}" if kind && !PairRequest::KINDS.key?(kind)

    @slug = slug
    @kind = kind || "learning"
    @title = title
    @description = description
    @date = date.to_date
    @updated = updated&.to_date
    @body = body
  end

  def last_modified
    updated || date
  end

  # The files are ours and reviewed in PRs, but raw HTML stays off anyway.
  def html
    Commonmarker.to_html(body, options: {
      extension: { table: true, strikethrough: true, autolink: true },
      render: { unsafe: false }
    }).html_safe
  end

  # The body split just before its second section heading, where the in-post
  # prompt goes: after the reader has had the intro and one section. A post
  # with fewer than two headings comes back whole, with no second part.
  def html_parts
    rendered = html
    second_heading = rendered.to_enum(:scan, /<h2[\s>]/).map { Regexp.last_match.begin(0) }[1]
    return [rendered, nil] unless second_heading

    [rendered[0...second_heading].html_safe, rendered[second_heading..].html_safe]
  end

  def to_param
    slug
  end
end

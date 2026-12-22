module BlogHelper
  # The in-post prompt's question, written for each kind: the kind labels
  # don't all read well after "Looking for a".
  PROMPT_QUESTIONS = {
    "learning" => "Looking for someone to learn with?",
    "mock_interviews" => "Looking for a mock interview partner?",
    "project" => "Looking for someone to build a project with?",
    "skill_swap" => "Looking for someone to swap skills with?",
    "code_review" => "Looking for someone to swap code reviews with?",
    "accountability" => "Looking for an accountability partner?"
  }.freeze

  def blog_prompt_question(post)
    PROMPT_QUESTIONS.fetch(post.kind)
  end

  def blog_posting_json_ld(post)
    pairin = { "@type": "Organization", name: "Pairin", url: canonical_url("/") }

    {
      "@context": "https://schema.org",
      "@type": "BlogPosting",
      headline: post.title,
      description: post.description,
      datePublished: post.date.iso8601,
      dateModified: post.last_modified.iso8601,
      url: canonical_url(blog_post_path(post)),
      mainEntityOfPage: canonical_url(blog_post_path(post)),
      image: image_url("og-default.png"),
      author: pairin,
      publisher: pairin.merge(logo: image_url("logo.png"))
    }.to_json
  end
end

# A public landing page for one kind of partner search (#281), for people who
# search for exactly that ("mock interview partner"). Learning partner lives on
# the home page. Every page has to be useful with no open searches at all.
class KindPage
  # Below this, an open-search count looks empty rather than alive.
  SHOW_COUNT_FROM = 5

  PAGES = {
    "mock_interviews" => {
      short_name: "Mock interviews",
      example: {
        search: "React interview prep", tags: ["React", "JavaScript"], commitment: "A few weeks",
        messages: [["Priya", "I'm preparing for frontend roles too. Want to do two rounds a week?"], ["Tom", "Yes. Tuesday at 7? You interview me first, I'll pick a question for you."]],
        outcome: "First mock interview booked."
      },
      path: "/mock-interview-partner",
      title: "Find a Mock Interview Partner for Coding Interviews",
      description: "Practise coding interviews with someone preparing too. Take turns interviewing each other, give feedback, and keep going every week. Free.",
      h1: "Find a mock interview partner",
      intro: "Practising out loud with another person is the closest thing to a real interview. On Pairin you find someone preparing at the same time, take turns interviewing each other, and keep it going every week.",
      suits: [
        "Students preparing for placements or a first developer job",
        "Developers practising coding (DSA) and behavioural rounds",
        "Anyone who goes quiet when they have to explain their thinking out loud"
      ],
      faqs: [
        { q: "How does a mock interview with a partner work?", a: "You book an hour. Each of you interviews the other for about 30 minutes with a question you picked and read the solution to beforehand. Then you give feedback and swap." },
        { q: "Where do we find interview questions?", a: "Free lists like Grind 75 from Tech Interview Handbook are a good start. For behavioural rounds, Tech Interview Handbook also has a free list of common questions." },
        { q: "Do we need to be at the same level?", a: "It helps. At a similar level, you can both ask and answer questions that stretch you. You can see each person's level before you commit." }
      ]
    },
    "code_review" => {
      short_name: "Code review",
      example: {
        search: "Swap reviews on our side projects", tags: ["Python", "Django"], commitment: "1–3 months",
        messages: [["Lena", "Sent you my first PR: search filters, about 90 lines. Mostly unsure about the query."], ["Omar", "On it tonight. Mine's the login form, feel free to be picky."]],
        outcome: "Two reviews swapped this week."
      },
      path: "/code-review-partner",
      title: "Find a Code Review Partner to Swap Reviews With",
      description: "Swap code reviews with another developer. Each week you send one small piece of code and review theirs, with kind, specific feedback. Free.",
      h1: "Find a code review partner",
      intro: "Having someone else read your code is how you learn what you can't see yourself. On Pairin you find someone to swap reviews with: each week you send one small piece of code and review theirs.",
      suits: [
        "Self-taught developers without a team to review their code",
        "People building portfolio projects",
        "Juniors who want practice giving and taking reviews"
      ],
      faqs: [
        { q: "How does a code review swap work?", a: "Each week you both send one small, finished piece of code, ideally as a pull request, with a few lines on what it does and what feedback you want. Then you review each other's within a day." },
        { q: "How much code should I send?", a: "Around 100 lines, and never more than 400. Small changes get better reviews." },
        { q: "Do we need to use the same language?", a: "It's easiest if you both know the language, but reviewing code in a language you're learning is good practice too." }
      ]
    },
    "accountability" => {
      short_name: "Accountability",
      example: {
        search: "Weekly goals while learning JavaScript", tags: ["JavaScript"], commitment: "Open-ended",
        messages: [["Mia", "This week: finish the arrays chapter and two practice problems."], ["Ben", "Mine: deploy my portfolio. Check in Friday evening?"]],
        outcome: "Friday check-in agreed."
      },
      path: "/accountability-partner",
      title: "Find an Accountability Partner for Learning to Code",
      description: "Keep learning to code with an accountability partner. Share your goals at the start of each week and check in at the end. A few minutes a week. Free.",
      h1: "Find an accountability partner for coding",
      intro: "Most people who stop learning to code don't decide to stop. They miss a week, then another. An accountability partner gives you a reason to show up: you share your goals at the start of the week and check in at the end.",
      suits: [
        "People learning alone from courses or books",
        "Career switchers fitting learning around a busy week",
        "Anyone who starts strong and then fades"
      ],
      faqs: [
        { q: "What does an accountability partner do?", a: "You each share one to three goals at the start of the week, then check in on a set day to say what you got done. Missing a goal is fine, as long as you say so." },
        { q: "Do we have to code together?", a: "No. You each work on your own goals. You only need a few lines in chat each week." },
        { q: "Do we need to learn the same thing?", a: "No, but it helps if your goals are about the same size, so neither of you feels behind." }
      ]
    },
    "skill_swap" => {
      short_name: "Skill swap",
      example: {
        search: "My Rails for your AI coding tools", tags: ["Rails", "AI"], commitment: "A few weeks",
        messages: [["Ana", "I can help with Rails. I'd love to learn how you use AI tools day to day."], ["Kai", "Deal. First half on your app, second half on my setup?"]],
        outcome: "Swap agreed: 45 minutes each."
      },
      path: "/skill-swap-partner",
      title: "Swap Programming Skills With a Partner",
      description: "Teach what you know and learn what you don't. Find a developer to swap programming skills with, half your skill, half theirs. Free.",
      h1: "Swap programming skills with a partner",
      intro: "You know something someone else wants to learn, and they know something you want. A skill swap splits the time: half on your skill, half on theirs.",
      suits: [
        "Developers moving to a new language or stack",
        "Experienced developers who want to pick up something new, like AI coding tools",
        "People who learn best by teaching"
      ],
      faqs: [
        { q: "How does a skill swap work?", a: "You agree on what each of you will help the other with, then split each session in two, or alternate weeks. You work on real problems rather than giving lectures." },
        { q: "Do I need to be an expert?", a: "No. You only need to know a bit more than your partner about your half." },
        { q: "What can we swap?", a: "Anything programming-related: a language, a framework, testing, git, interview skills or tools." }
      ]
    },
    "project" => {
      short_name: "Projects",
      example: {
        search: "Build a habit tracker in React", tags: ["React", "Node.js"], commitment: "1–3 months",
        messages: [["Sam", "Shall we keep version one to 4 features and ship in 5 weeks?"], ["Noor", "Yes. I'll set up the repo tonight and add you."]],
        outcome: "Shared repo created."
      },
      path: "/project-partner",
      title: "Find a Partner to Build a Coding Project With",
      description: "Build a real project with another developer. Agree on something small, share a GitHub repository and finish it together in a few weeks. Free.",
      h1: "Find a partner to build a project with",
      intro: "Building something real teaches you more than another tutorial, and it's easier to finish when someone else is counting on you. On Pairin you find a partner, agree on a small project and build it together over a few weeks.",
      suits: [
        "People building a portfolio",
        "Anyone who has finished tutorials and wants to make something",
        "Developers who want practice working in a shared repository"
      ],
      faqs: [
        { q: "What kind of project should we pick?", a: "Something small you can finish in 4 to 6 weeks, with 3 to 5 features in the first version. Small and finished beats big and abandoned." },
        { q: "How do we work on the same code?", a: "A shared GitHub repository, with a weekly call to show what you built, merge it and plan the next week." },
        { q: "Do we need to know the same stack?", a: "It helps to share at least one language. You can say which stack you'd like in your search." }
      ]
    }
  }.freeze

  FREE_FAQ = { q: "Is it free?", a: "Yes. Pairin is free to use, and there are no paid plans." }.freeze

  def self.all
    PAGES.keys.map { |kind| new(kind) }
  end

  attr_reader :kind

  def initialize(kind)
    @kind = kind
    @page = PAGES.fetch(kind)
  end

  def path = @page[:path]
  def title = @page[:title]
  def description = @page[:description]
  def h1 = @page[:h1]
  def intro = @page[:intro]
  def suits = @page[:suits]
  def faqs = @page[:faqs] + [FREE_FAQ]
  def example = @page[:example]
  def short_name = @page[:short_name]
  def label = PairRequest::KINDS.fetch(kind)[:label]
  def hint = PairRequest::KINDS.fetch(kind)[:hint]
  def steps = StarterGuide.new(kind).steps
  def ref = "#{path.delete_prefix('/')}-page"

  def others
    self.class.all.reject { |page| page.kind == kind }
  end

  # Open searches anyone signed out could end up applying to: on, not yet
  # partnered, and posted by an adult. Under-18s' searches never count.
  def open_searches
    PairRequest.public_send("kind_#{kind}").switched_on.where.missing(:partnership).where(user: User.adults).count
  end

  # The newest searches of this kind on the public board, for the page's block.
  def latest_searches(limit: 4)
    PairRequest.on_public_board.public_send("kind_#{kind}").includes(:user, :tags).order(created_at: :desc, id: :desc).limit(limit)
  end

  def show_count?
    open_searches >= SHOW_COUNT_FROM
  end
end

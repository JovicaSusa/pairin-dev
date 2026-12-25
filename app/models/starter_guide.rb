# The "How to start" card a new partnership sees, one per kind of search.
# Text approved on 2026-12-10 (#277). A step's optional link is shown after
# its text and opens in a new tab.
class StarterGuide
  # What the card is about, for "How to start: mock interviews".
  NAMES = {
    "learning" => "learning together",
    "mock_interviews" => "mock interviews",
    "project" => "building a project together",
    "skill_swap" => "skill swaps",
    "code_review" => "code review swaps",
    "accountability" => "accountability"
  }.freeze

  STEPS = {
    "learning" => [
      { text: "Agree on what you're learning and how: one course you both follow, a book, or a list of topics." },
      { text: "Pick a fixed time each week, for example \"Tuesdays at 7\". A set time survives busy weeks better than \"sometime\"." },
      {
        text: "Work on the code together, not just side by side. One types, the other guides, and you swap every 15 to 20 minutes.",
        link: { label: "Our guide to the driver/navigator technique explains how", href: "https://pairin.dev/blog/driver-navigator-pair-programming" }
      },
      { text: "End each session by saying what you'll each do before the next one." },
      { text: "Add your shared goal below, so you both know what you're aiming at." }
    ],
    "mock_interviews" => [
      { text: "Book a 1-hour call. You'll each interview the other for about 30 minutes, then swap." },
      {
        text: "Before the call, pick one question for your partner and read its solution.",
        link: { label: "Grind 75 is a free list to pick from", href: "https://www.techinterviewhandbook.org/grind75" }
      },
      { text: "As the interviewer, read the question, then mostly listen. Give a hint only when they're stuck." },
      {
        text: "Use the last 5 minutes of each turn for feedback on four things: how clearly they explained, how they solved it, the code, and how they tested it.",
        link: { label: "Our free mock interview kit has a timer and this scorecard", href: "https://pairin.dev/tools/mock-interview" }
      },
      {
        text: "For behavioural rounds, use the same swap, answered with STAR (situation, task, action, result).",
        link: { label: "Pick a question from this free list", href: "https://www.techinterviewhandbook.org/behavioral-interview-questions/" }
      }
    ],
    "project" => [
      { text: "Agree on one small project you could finish in 4 to 6 weeks. Small and finished beats big and abandoned." },
      { text: "Create a shared GitHub repository and give each other access." },
      { text: "Write down the first version in 3 to 5 features, and split the first week's work." },
      { text: "Meet once a week to show what you built, merge it, and plan the next week." },
      { text: "Add the project as your shared goal below." }
    ],
    "skill_swap" => [
      { text: "Write down what each of you will help the other with, for example \"Rails for you, AI coding tools for me\"." },
      { text: "Split each session in two: half on one skill, half on the other. Or alternate weeks." },
      { text: "Teach by doing: work on a real problem together rather than giving a lecture." },
      { text: "Before you finish, agree on one small thing each of you will practise before the next session." }
    ],
    "code_review" => [
      { text: "Each week, send your partner one small, finished piece of code, around 100 lines and never more than 400. A pull request works well." },
      { text: "Add two or three lines: what it does, why, and what you most want feedback on." },
      { text: "As the reviewer, check the big picture first, then the details: does it work, is it simpler than it could be, are the names clear, are there tests." },
      { text: "Be kind and specific. Comment on the code, not the person, say why, and point out what's good. Mark small points \"Nit:\"." },
      {
        text: "Reply within a day and keep each review under an hour.",
        link: { label: "Google's code review guide has more", href: "https://google.github.io/eng-practices/review/reviewer/" }
      }
    ],
    "accountability" => [
      { text: "At the start of each week, send each other one to three goals for the week. Make them small enough to finish." },
      { text: "Pick a day to check in, for example Friday evening, and say what you got done." },
      { text: "If you missed a goal, say so and what got in the way. No judgement, just honesty." },
      { text: "Keep it short. A few lines in chat is enough." },
      { text: "Every month, look back together at what you finished." }
    ]
  }.freeze

  def initialize(kind)
    @kind = kind
  end

  def steps
    STEPS.fetch(@kind)
  end

  def name
    NAMES.fetch(@kind)
  end

  def title
    "How to start: #{name}"
  end
end

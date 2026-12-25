# The free mock interview kit at /tools/mock-interview: questions to pick from,
# a timer for one 30-minute turn and a scorecard, for two people practising
# together. Nothing is saved. The format matches the "How to run a mock
# interview" blog post: 30 minutes each, feedback in the last five.
module MockInterviewKit
  RATINGS = ["Not yet", "Getting there", "Good", "Strong"].freeze

  TYPES = {
    "coding" => {
      label: "Coding",
      intro: "One problem per turn. The candidate talks through their thinking the whole time.",
      phases: [["Clarify the problem", 5], ["Plan an approach", 5], ["Write the code", 12], ["Test it", 3], ["Feedback", 5]],
      criteria: [
        ["Communication", "Asked clarifying questions and explained the approach while coding"],
        ["Problem solving", "Understood the problem, found a sound approach, talked about trade-offs"],
        ["Code", "Correct, readable, without too many slips"],
        ["Testing", "Checked normal and edge cases and caught their own bugs"]
      ],
      questions: [
        ["coding-pair-sum", "Easy", "Given a list of numbers and a target, return the positions of two numbers that add up to the target.", "A hash of the numbers seen so far finds the answer in one pass, O(n). Ask what should happen if there's no pair."],
        ["coding-brackets", "Easy", "Given a string of brackets like \"([]{})\", say whether every bracket is closed in the right order.", "Push opening brackets on a stack and pop on a closing one. An empty string counts as balanced."],
        ["coding-first-unique", "Easy", "Find the first character in a string that appears only once, or say there isn't one.", "Count every character in one pass, then find the first with a count of 1 in a second pass."],
        ["coding-reverse-list", "Easy", "Reverse a singly linked list and return the new head.", "Keep three pointers: previous, current and next. Follow-up: can they do it recursively?"],
        ["coding-max-depth", "Easy", "Return the depth of a binary tree: the number of nodes on the longest path from the root to a leaf.", "1 + the larger of the two subtrees' depths. An empty tree has depth 0."],
        ["coding-climbing-stairs", "Easy", "You can climb one or two steps at a time. In how many ways can you climb a staircase of n steps?", "Ways(n) = ways(n - 1) + ways(n - 2), like Fibonacci. Watch for plain recursion that's exponential."],
        ["coding-merge-ranges", "Medium", "Given a list of time ranges like [1, 3] and [2, 6], merge the ones that overlap.", "Sort by start time, then extend the last merged range or start a new one. Ask whether touching ranges count as overlapping."],
        ["coding-max-subarray", "Medium", "Find the largest sum of any run of consecutive numbers in a list that can contain negatives.", "Keep a running sum and start again when it would be better to drop what came before. Ask about a list of only negatives."],
        ["coding-anagram-groups", "Medium", "Given a list of words, group the words that are anagrams of each other.", "Use each word's sorted letters (or a letter count) as a hash key."],
        ["coding-islands", "Medium", "Given a grid of land and water, count the islands. Cells connect up, down, left and right.", "Scan the grid. On each unvisited land cell, add one and mark its whole island with BFS or DFS."],
        ["coding-longest-unique-run", "Medium", "Find the length of the longest part of a string with no repeated characters.", "A sliding window with the last position of each character, O(n)."],
        ["coding-rotate-grid", "Medium", "Rotate a square grid of numbers 90 degrees clockwise, without making a second grid.", "Swap across the diagonal, then reverse each row. Ask them to walk through a 3 by 3 grid."],
        ["coding-top-words", "Medium", "Given a list of words and a number k, return the k most common words.", "Count them, then use a heap of size k or sort the counts. Ask how ties should be ordered."],
        ["coding-rotated-search", "Medium", "A sorted list was rotated at an unknown point, like [4, 5, 6, 1, 2, 3]. Find a given number in O(log n).", "Binary search: one half is always sorted, so check whether the target falls inside it."],
        ["coding-rainwater", "Hard", "Given the heights of a row of bars, work out how much rainwater collects between them.", "Water above each bar = the lower of the tallest bars to its left and right, minus its height. Two pointers do it in O(n) with no extra lists."],
        ["coding-merge-sorted-lists", "Hard", "Merge k sorted linked lists into one sorted list.", "Keep the head of each list in a min-heap: O(n log k). Ask how it compares with merging the lists two at a time."],
        ["coding-word-ladder", "Hard", "Given a start word, an end word and a dictionary, find the fewest one-letter changes from start to end, where every step is a dictionary word.", "Breadth-first search over words. Finding neighbours by changing each letter (or with patterns like \"h*t\") is the slow part to discuss."],
        ["coding-two-sorted-median", "Hard", "Find the median of two sorted lists together, faster than merging them.", "Binary search for a split in the shorter list so that everything on the left is no bigger than everything on the right: O(log(min(m, n)))."]
      ]
    },
    "behavioural" => {
      label: "Behavioural",
      intro: "Two or three questions per turn. The candidate answers each with a real story, using STAR: situation, task, action, result.",
      phases: [["First question", 8], ["Second question", 8], ["Third question", 9], ["Feedback", 5]],
      criteria: [
        ["Situation and task", "The background was clear and short"],
        ["Their own actions", "Clear what they did, not only what the team did"],
        ["Result", "Ended with an outcome, ideally one you can measure"],
        ["Clear and concise", "Easy to follow, about two minutes long"]
      ],
      questions: [
        ["behavioural-proud-project", nil, "Tell me about a project you're proud of.", "Ask what they would do differently now."],
        ["behavioural-disagreement", nil, "Tell me about a time you disagreed with someone you worked or studied with.", "Listen for how they handled it, not who was right."],
        ["behavioural-mistake", nil, "Tell me about a mistake you made and what you did next.", "A good answer owns the mistake and says what changed afterwards."],
        ["behavioural-learn-fast", nil, "Tell me about a time you had to learn something new quickly.", "Ask how they decided what to learn first."],
        ["behavioural-deadline", nil, "Tell me about a time you couldn't finish something on time.", "Listen for when they told people, not only what went wrong."],
        ["behavioural-feedback", nil, "Tell me about some feedback that was hard to hear.", "Ask what they did differently because of it."],
        ["behavioural-helped", nil, "Tell me about a time you helped someone else get unstuck.", "Check they explain how they helped, not just that they did."],
        ["behavioural-priorities", nil, "Tell me about a time you had more to do than time to do it.", "Listen for how they chose what to drop."],
        ["behavioural-unclear", nil, "Tell me about a time the goal or requirements weren't clear.", "A good answer shows them asking questions instead of guessing."],
        ["behavioural-why-role", nil, "Why do you want this kind of role, and why now?", "Not a STAR question, but common as an opener. It should sound specific, not rehearsed."]
      ]
    },
    "system_design" => {
      label: "System design",
      intro: "One design per turn, usually for candidates with a few years of experience. The candidate draws the parts and talks through the trade-offs.",
      phases: [["Requirements", 5], ["High-level design", 10], ["Deep dive and scaling", 10], ["Feedback", 5]],
      criteria: [
        ["Requirements", "Asked what the system must do and how big it gets before designing"],
        ["High-level design", "The main parts and how data moves between them were clear"],
        ["Trade-offs", "Explained why each choice, and what it costs"],
        ["Scaling", "Knew what breaks first as it grows, and how to fix it"]
      ],
      questions: [
        ["design-url-shortener", nil, "Design a URL shortener.", "How are short codes made unique? What happens with a hundred times more reads than writes?"],
        ["design-chat", nil, "Design a chat app for one-to-one messages.", "How do messages reach someone who is offline? How is the order of messages kept?"],
        ["design-news-feed", nil, "Design the home feed of a social network.", "Build the feed when someone posts, or when someone reads? What about accounts with millions of followers?"],
        ["design-rate-limiter", nil, "Design a rate limiter for a public API.", "Where does the count live when there are many servers? Fixed window or sliding window?"],
        ["design-file-sync", nil, "Design a service that keeps files in sync across someone's devices.", "How are only the changed parts of a file sent? What happens when two devices edit the same file?"],
        ["design-notifications", nil, "Design a service that sends email and push notifications.", "How are retries handled without sending the same notification twice?"],
        ["design-autocomplete", nil, "Design search autocomplete for a large site.", "How are suggestions ranked? How fresh do they need to be?"],
        ["design-ride-matching", nil, "Design how a ride app matches riders with nearby drivers.", "How are drivers near a point found quickly? How often do drivers send their location?"]
      ]
    }
  }.freeze

  Question = Data.define(:id, :type, :level, :text, :hint)
  LEVELS = ["Easy", "Medium", "Hard"].freeze

  Type = Data.define(:key, :label, :intro, :phases, :criteria, :questions) do
    def minutes = phases.sum(&:last)
    def levels = LEVELS & questions.map(&:level)
  end

  def self.types
    TYPES.map do |key, type|
      Type.new(
        key:, label: type[:label], intro: type[:intro], phases: type[:phases], criteria: type[:criteria],
        questions: type[:questions].map { |id, level, text, hint| Question.new(id:, type: key, level:, text:, hint:) }
      )
    end
  end

  def self.type(key) = types.find { |type| type.key == key }

  def self.question(id) = types.flat_map(&:questions).find { |question| question.id == id }
end

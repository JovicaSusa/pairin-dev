# The free interview feedback form at /tools/interview-feedback: yes/no
# questions about how a practice (or real) interview went, each with one fix
# for a "no". Phrased so "yes" is good. Nothing is saved.
module InterviewFeedback
  # [id, question, short label for "went well", tip for a "no"]
  COMMON = [
    ["calm", "Did you stay calm after a mistake?", "Stayed calm after mistakes",
      "Mistakes are normal. Say \"I see a bug here\", fix it and carry on. Recovering well often counts for more than never slipping."]
  ].freeze

  TYPES = {
    "coding" => {
      label: "Coding",
      items: [
        ["clarify", "Did you ask questions before starting: inputs, edge cases, limits?", "Asked clarifying questions",
          "Before writing anything, spend two minutes on questions: how big can the input be, can it be empty, are there duplicates? Then repeat the problem back in your own words."],
        ["example", "Did you work through an example by hand before coding?", "Worked an example first",
          "Solve a small example out loud before you code. It often shows you the approach, and catches a misunderstanding early."],
        ["simple-first", "Did you describe a simple solution first, even a slow one?", "Started with a simple solution",
          "Say the brute-force version and its cost in one sentence, then improve it. It shows you can solve the problem and gives you something to fall back on."],
        ["stuck", "When you got stuck, did you say what you were thinking, rather than freezing?", "Talked through being stuck",
          "Say what you know and where you're stuck: \"It's a graph problem; I'm not sure how to avoid visiting nodes twice.\" Interviewers can help with that, not with silence."],
        ["silence", "Did you avoid going quiet for more than a minute?", "Kept talking",
          "Narrate small steps as you go: \"now I'm handling the empty case\". If you need quiet to think, say so: \"give me 30 seconds to think this through\"."],
        ["complexity", "Did you state the time and space complexity?", "Stated the complexity",
          "End every solution with one line: \"This is O(n) time and O(n) space, because of the hash.\" Practise it until it's automatic."],
        ["testing", "Did you test your code with an example and an edge case?", "Tested the code",
          "When you finish, walk through your code line by line with a small input, then an edge case: empty, one item, duplicates, negatives."],
        ["hints", "Did you pick up on the interviewer's hints?", "Used the hints",
          "A question from the interviewer mid-way is usually a hint. Stop and consider it. \"Are you suggesting I sort first?\" is a fine thing to ask."],
        ["time", "Did you finish in time?", "Finished in time",
          "Time-box each step: about 5 minutes to clarify, 5 to plan, the rest to code and test. If you're running over, say so and finish what you have."]
      ]
    },
    "behavioural" => {
      label: "Behavioural",
      items: [
        ["specific", "Did you tell a specific story, not \"I usually…\"?", "Told a specific story",
          "Interviewers want one real time it happened. Start with when and where: \"Last spring, on our team's checkout project…\""],
        ["structure", "Did your answer have a clear shape: the situation, what you did, what happened?", "Gave it a clear shape",
          "Use situation, task, action, result: a sentence or two of setup, most of the time on what you did, then how it ended."],
        ["i-not-we", "Did you say \"I\" for your own part, not only \"we\"?", "Made your own part clear",
          "\"We\" hides what you did. Say \"I\" for your own decisions and work, even in a team story."],
        ["result", "Did you end with a result, ideally a number?", "Ended with a result",
          "Finish with what changed: \"the page loaded in half the time\", \"we shipped two weeks early\". If it went badly, say what you learned."],
        ["length", "Did you answer in about two minutes, not five or more?", "Kept it to about two minutes",
          "Aim for two minutes. Practise each story with a timer and cut the setup first: it's usually the longest part."],
        ["on-question", "Did you answer the question that was asked?", "Answered the question asked",
          "Repeat the question to yourself before you start. If your story only partly fits, say how it connects."],
        ["ready", "Did you have a story ready, rather than blanking?", "Had a story ready",
          "Prepare five or six stories before interviews: a conflict, a failure, a tight deadline, leading something, a mistake. Most questions fit one of them."]
      ]
    },
    "system_design" => {
      label: "System design",
      items: [
        ["requirements", "Did you ask about requirements and scale first?", "Clarified requirements and scale",
          "Start with questions: who uses it, which features matter most, how many users and requests. Write the answers where you can both see them."],
        ["big-picture", "Did you sketch the big picture before the details?", "Sketched the big picture first",
          "Draw the main boxes first: clients, servers, database, cache. Go deep only once the whole flow is agreed."],
        ["trade-offs", "Did you explain trade-offs: why this and not that?", "Explained trade-offs",
          "For each choice, name an alternative and why you didn't pick it: \"SQL here, because we need transactions; a key-value store would scale more easily.\""],
        ["failures", "Did you cover what breaks under load, or when a part fails?", "Covered load and failures",
          "Ask yourself: what's the bottleneck at ten times the traffic, and what happens if this server dies? Then add caching, replicas or queues where they help."],
        ["aloud", "Did you explain your thinking as you drew?", "Explained as you went",
          "The interviewer can only judge what they hear. Say why each box is there as you draw it."],
        ["time", "Did you keep track of time?", "Kept track of time",
          "Split it roughly: 5 minutes on requirements, 10 on the overall design, 20 going deep, 5 to wrap up. Check the clock at each step."]
      ]
    }
  }.freeze

  Item = Data.define(:id, :question, :label, :tip)

  Type = Data.define(:key, :label, :items) do
    def to_param = key
  end

  def self.types
    @types ||= TYPES.map do |key, type|
      Type.new(key:, label: type[:label], items: (type[:items] + COMMON).map { |item| Item.new(*item) })
    end
  end

  def self.type(key)
    types.find { |type| type.key == key }
  end
end

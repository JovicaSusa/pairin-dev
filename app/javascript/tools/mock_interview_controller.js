import { Controller } from "@hotwired/stimulus"

// The mock interview kit (/tools/mock-interview): a timer for one turn, split
// into phases, and a scorecard that can be copied as text. Nothing is saved.
// Buttons stay hidden until this connects, so the page still reads without JS.
export default class extends Controller {
  static targets = ["clock", "status", "phase", "toggle", "turn", "controls", "link", "copyLinkButton",
    "scorecard", "scorecardControls", "copied",
    "card", "questionBox", "emptyBox", "levelBadge", "questionText", "hintBox", "hint", "linkBox",
    "levelButton", "anotherButton", "browseLink"]
  static values = { phases: Array, type: String, question: String, questions: Array, current: String,
    level: String, shareBase: String }

  connect() {
    this.total = this.phasesValue.reduce((sum, [, minutes]) => sum + minutes * 60, 0)
    this.remaining = this.total
    this.turn = 1
    this.controlsTarget.classList.remove("hidden")
    this.scorecardControlsTarget.classList.remove("hidden")
    this.render()
    this.renderQuestion()
  }

  // "Another question": a random one at the chosen level, never the one on screen.
  another(event) {
    event.preventDefault()
    const pool = this.questionsValue.filter((q) => !this.levelValue || q.level === this.levelValue)
    const others = pool.filter((q) => q.id !== this.currentValue)
    const pick = (others.length ? others : pool)[Math.floor(Math.random() * (others.length || pool.length))]
    if (pick) this.show(pick)
  }

  // A level chip sets the filter, and swaps the question if it isn't at that level.
  pickLevel(event) {
    event.preventDefault()
    this.levelValue = event.currentTarget.dataset.level || ""
    const current = this.questionsValue.find((q) => q.id === this.currentValue)
    if (!current || (this.levelValue && current.level !== this.levelValue)) {
      this.another(event)
    } else {
      this.renderQuestion()
    }
  }

  // A question from a list. One of another type needs that type's timer and
  // scorecard, so that link loads the page as usual.
  choose(event) {
    const pick = this.questionsValue.find((q) => q.id === event.currentTarget.dataset.id)
    if (!pick) return

    event.preventDefault()
    const fromBelow = !this.cardTarget.contains(event.currentTarget)
    if (this.levelValue && pick.level !== this.levelValue) this.levelValue = ""
    this.show(pick)
    if (fromBelow) this.cardTarget.scrollIntoView({ behavior: "smooth", block: "start" })
  }

  disconnect() {
    this.stopTicking()
  }

  toggle() {
    if (this.timer) {
      this.remaining = this.secondsLeft()
      this.stopTicking()
    } else {
      if (this.remaining <= 0) this.remaining = this.total
      this.endsAt = Date.now() + this.remaining * 1000
      this.timer = setInterval(() => this.tick(), 250)
      if (this.remaining === this.total) this.track("mock_interview_kit_timer_started")
    }
    this.render()
  }

  reset() {
    this.stopTicking()
    this.remaining = this.total
    this.render()
    this.statusTarget.textContent = "Press start when the candidate hears the question."
  }

  swap() {
    this.turn = this.turn === 1 ? 2 : 1
    this.reset()
    this.statusTarget.textContent = "Roles swapped. Press start for the next turn."
  }

  tick() {
    this.remaining = this.secondsLeft()
    if (this.remaining <= 0) {
      this.remaining = 0
      this.stopTicking()
    }
    this.render()
  }

  async copyLink(event) {
    const button = event.currentTarget
    if (await this.copy(this.linkTarget.value)) {
      button.textContent = "Link copied"
      this.track("mock_interview_kit_link_copied")
    } else {
      this.linkTarget.select()
    }
  }

  async copyFeedback() {
    const form = this.scorecardTarget
    const lines = [`Mock interview feedback (${this.typeLabel()})`]
    if (this.questionValue) lines.push(`Question: ${this.questionValue}`)
    lines.push("")
    form.querySelectorAll("fieldset[data-criterion]").forEach((fieldset) => {
      const picked = fieldset.querySelector("input:checked")
      lines.push(`${fieldset.dataset.criterion}: ${picked ? picked.value : "-"}`)
    })
    const keep = form.elements.keep.value.trim()
    const change = form.elements.change.value.trim()
    if (keep) lines.push("", `Keep doing: ${keep}`)
    if (change) lines.push("", `Change next time: ${change}`)

    if (await this.copy(lines.join("\n"))) {
      this.copiedTarget.textContent = "Copied. Paste it where you both can see it."
      this.track("mock_interview_kit_feedback_copied")
    } else {
      this.copiedTarget.textContent = "Couldn't copy. Select the text and copy it yourself."
    }
  }

  clear() {
    this.scorecardTarget.reset()
    this.copiedTarget.textContent = ""
  }

  // private

  show(question) {
    this.currentValue = question.id
    this.questionValue = question.text
    this.hintBoxTarget.open = false
    const params = new URLSearchParams({ q: question.id })
    if (this.levelValue) params.set("level", this.levelValue.toLowerCase())
    history.replaceState(history.state, "", `${location.pathname}?${params}#kit`)
    this.renderQuestion()
  }

  renderQuestion() {
    const question = this.questionsValue.find((q) => q.id === this.currentValue)
    const shown = Boolean(question)
    this.questionBoxTarget.classList.toggle("hidden", !shown)
    this.emptyBoxTarget.classList.toggle("hidden", shown)
    this.linkBoxTarget.classList.toggle("hidden", !shown)
    if (this.hasCopyLinkButtonTarget) {
      this.copyLinkButtonTarget.classList.toggle("hidden", !shown || !navigator.clipboard)
      this.copyLinkButtonTarget.textContent = "Copy link for your partner"
    }

    if (shown) {
      this.questionTextTarget.textContent = question.text
      this.hintTarget.textContent = question.hint
      this.levelBadgeTarget.textContent = question.level || ""
      this.levelBadgeTarget.classList.toggle("hidden", !question.level)
      this.linkTarget.value = `${this.shareBaseValue}?q=${question.id}`
    }

    if (shown) this.anotherButtonTarget.textContent = "Another question"
    this.anotherButtonTarget.classList.toggle("bg-orange", !shown)
    this.anotherButtonTarget.classList.toggle("bg-white", shown)

    this.levelButtonTargets.forEach((button) => {
      const on = (button.dataset.level || "") === this.levelValue
      button.classList.toggle("bg-purple", on)
      button.classList.toggle("text-white", on)
      button.classList.toggle("bg-white", !on)
      button.classList.toggle("text-black", !on)
      if (on) button.setAttribute("aria-current", "true")
      else button.removeAttribute("aria-current")
    })

    this.browseLinkTargets.forEach((link) => {
      const on = link.dataset.id === this.currentValue
      link.classList.toggle("font-bold", on)
      link.classList.toggle("text-purple", on)
      if (on) link.setAttribute("aria-current", "true")
      else link.removeAttribute("aria-current")
    })
  }

  render() {
    const seconds = Math.ceil(this.remaining)
    this.clockTarget.textContent = `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, "0")}`
    this.toggleTarget.textContent = this.timer ? "Pause" : (this.remaining < this.total && this.remaining > 0 ? "Resume" : "Start")
    this.turnTarget.textContent = `Turn ${this.turn} of 2`

    const current = this.remaining === this.total ? -1 : this.currentPhase()
    this.phaseTargets.forEach((phase, i) => {
      phase.classList.toggle("border-black", i === current)
      phase.classList.toggle("bg-yellow-50", i === current)
      phase.classList.toggle("font-bold", i === current)
      phase.classList.toggle("text-gray-400", current > i)
    })

    if (this.remaining === 0) {
      this.statusTarget.textContent = "Time's up. Copy the feedback, then swap roles."
    } else if (current >= 0) {
      this.statusTarget.textContent = `${this.timer ? "Now" : "Paused"}: ${this.phasesValue[current][0]}`
    }
  }

  currentPhase() {
    let elapsed = this.total - this.remaining
    for (let i = 0; i < this.phasesValue.length; i++) {
      elapsed -= this.phasesValue[i][1] * 60
      if (elapsed < 0) return i
    }
    return this.phasesValue.length - 1
  }

  secondsLeft() {
    return Math.max(0, (this.endsAt - Date.now()) / 1000)
  }

  stopTicking() {
    clearInterval(this.timer)
    this.timer = null
  }

  typeLabel() {
    return this.element.querySelector("nav [aria-current]")?.textContent.trim() || this.typeValue
  }

  async copy(text) {
    try {
      await navigator.clipboard.writeText(text)
      return true
    } catch {
      return false
    }
  }

  track(event) {
    window.posthog?.capture?.(event, { type: this.typeValue })
  }
}

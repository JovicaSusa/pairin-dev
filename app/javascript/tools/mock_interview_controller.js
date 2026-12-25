import { Controller } from "@hotwired/stimulus"

// The mock interview kit (/tools/mock-interview): a timer for one turn, split
// into phases, and a scorecard that can be copied as text. Nothing is saved.
// Buttons stay hidden until this connects, so the page still reads without JS.
export default class extends Controller {
  static targets = ["clock", "status", "phase", "toggle", "turn", "controls", "link", "copyLinkButton",
    "scorecard", "scorecardControls", "copied"]
  static values = { phases: Array, type: String, question: String }

  connect() {
    this.total = this.phasesValue.reduce((sum, [, minutes]) => sum + minutes * 60, 0)
    this.remaining = this.total
    this.turn = 1
    this.controlsTarget.classList.remove("hidden")
    this.scorecardControlsTarget.classList.remove("hidden")
    if (this.hasCopyLinkButtonTarget && navigator.clipboard) this.copyLinkButtonTarget.classList.remove("hidden")
    this.render()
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

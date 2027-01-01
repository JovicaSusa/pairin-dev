import { Controller } from "@hotwired/stimulus"

// The free interview feedback form (/tools/interview-feedback). Tabs switch the
// interview type in place; answering a question updates the feedback: a score,
// one fix for each "no", and what went well. Nothing leaves the browser except
// anonymous PostHog events.
export default class extends Controller {
  static targets = ["tab", "set", "form", "empty", "results", "score", "work", "workBox", "good", "goodBox", "copied"]
  static values = { type: String }

  connect() {
    this.answered = false
    this.update()
  }

  pick(event) {
    event.preventDefault()
    this.typeValue = event.currentTarget.dataset.type
    this.tabTargets.forEach((tab) => {
      const current = tab.dataset.type === this.typeValue
      tab.classList.toggle("bg-purple", current)
      tab.classList.toggle("text-white", current)
      tab.classList.toggle("bg-white", !current)
      tab.classList.toggle("text-black", !current)
      tab.classList.toggle("hover:bg-yellow-50", !current)
      if (current) tab.setAttribute("aria-current", "page")
      else tab.removeAttribute("aria-current")
    })
    this.setTargets.forEach((set) => set.classList.toggle("hidden", set.dataset.type !== this.typeValue))
    history.replaceState(null, "", `?type=${this.typeValue}#form`)
    this.update()
  }

  update() {
    const { answers, total } = this.answers()
    const good = answers.filter((answer) => answer.yes)
    const work = answers.filter((answer) => !answer.yes)

    this.emptyTarget.classList.toggle("hidden", answers.length > 0)
    this.resultsTarget.classList.toggle("hidden", answers.length === 0)
    if (answers.length === 0) return

    if (!this.answered) {
      this.answered = true
      this.track("interview_feedback_started")
    }

    this.scoreTarget.textContent = answers.length < total
      ? `${good.length} of ${answers.length} went well so far`
      : `${good.length} of ${total} went well`

    this.workBoxTarget.classList.toggle("hidden", work.length === 0)
    this.workTarget.replaceChildren(...work.map((answer) => {
      const li = document.createElement("li")
      li.className = "bg-white border-2 border-black rounded-lg p-3"
      const label = document.createElement("p")
      label.className = "font-bold text-sm"
      label.textContent = answer.question
      const tip = document.createElement("p")
      tip.className = "text-sm text-gray-700 leading-relaxed mt-1"
      tip.textContent = answer.tip
      li.append(label, tip)
      return li
    }))

    this.goodBoxTarget.classList.toggle("hidden", good.length === 0)
    this.goodTarget.replaceChildren(...good.map((answer) => {
      const li = document.createElement("li")
      li.textContent = `✓ ${answer.label}`
      return li
    }))
    this.copiedTarget.textContent = ""
  }

  async copy() {
    const { answers } = this.answers()
    const lines = [`Mock interview feedback (${this.currentSet().dataset.label})`, "", this.scoreTarget.textContent]
    const work = answers.filter((answer) => !answer.yes)
    const good = answers.filter((answer) => answer.yes)
    if (work.length) lines.push("", "Work on next time:", ...work.map((answer) => `- ${answer.question.replace(/^Did you /, "").replace(/\?$/, "")}: ${answer.tip}`))
    if (good.length) lines.push("", "Went well:", ...good.map((answer) => `- ${answer.label}`))
    lines.push("", "Made with pairin.dev/tools/interview-feedback")

    try {
      await navigator.clipboard.writeText(lines.join("\n"))
      this.copiedTarget.textContent = "Copied."
      this.track("interview_feedback_copied")
    } catch {
      this.copiedTarget.textContent = "Couldn't copy. Select the text and copy it yourself."
    }
  }

  clear() {
    this.currentSet().querySelectorAll("input:checked").forEach((input) => { input.checked = false })
    this.update()
  }

  // The answered questions of the type on show, in page order.
  answers() {
    const fieldsets = [...this.currentSet().querySelectorAll("fieldset")]
    const answers = fieldsets.flatMap((fieldset) => {
      const picked = fieldset.querySelector("input:checked")
      if (!picked) return []
      return [{ yes: picked.value === "yes", question: fieldset.querySelector("legend").textContent, label: fieldset.dataset.label, tip: fieldset.dataset.tip }]
    })
    return { answers, total: fieldsets.length }
  }

  currentSet() {
    return this.setTargets.find((set) => set.dataset.type === this.typeValue) || this.setTargets[0]
  }

  track(event) {
    window.posthog?.capture?.(event, { type: this.typeValue })
  }
}

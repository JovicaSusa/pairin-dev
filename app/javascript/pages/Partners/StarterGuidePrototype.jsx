// PROTOTYPE ONLY (ticket "Where the card shows and when it goes away",
// .scratch/partner-kind-starter-guides). Three placements of the per-kind
// "How to start" card on the Workspace, switchable via ?variant=A|B|C, and
// a week switch (?week=1|3) to see how each one fades. Sample copy only:
// the real text is the "Text of the six cards" ticket. Never merge to main.
import { useState } from "react";
import { ChevronDown, ChevronRight, Compass, X } from "lucide-react";
import PrototypeSwitcher from "@/components/PrototypeSwitcher";

export const VARIANTS = [
  { key: "A", name: "Top card, hide/show" },
  { key: "B", name: "Next to the goal" },
  { key: "C", name: "A tile in the grid" },
];
export const WEEKS = [
  { key: "1", name: "Week 1" },
  { key: "3", name: "Week 3" },
];

const KIND = "Mock interviews";
const STEPS = [
  "Book a 1-hour call. You'll each interview the other for 30 minutes.",
  <>
    Before the call, pick one question for your partner and read its solution.{" "}
    <a href="https://www.techinterviewhandbook.org/grind75" target="_blank" rel="noopener noreferrer" className="font-bold underline">Grind 75</a>{" "}
    is a free list to pick from.
  </>,
  "As the interviewer, read the question, then mostly listen. Hint only when they're stuck.",
  "Use the last 5 minutes for feedback: communication, problem solving, code, testing.",
  "Swap roles and go again.",
];

const PANEL = "rounded-2xl border-2 border-black shadow-[4px_4px_0px_0px_rgba(0,0,0,1)]";

function Steps({ steps = STEPS, className = "" }) {
  return (
    <ol className={`list-decimal space-y-1.5 pl-5 text-sm ${className}`}>
      {steps.map((s, i) => <li key={i}>{s}</li>)}
    </ol>
  );
}

function Heading({ small }) {
  return (
    <span className={`flex items-center gap-1.5 font-bold ${small ? "text-sm" : "text-base md:text-lg"}`}>
      <Compass className="h-4 w-4 md:h-5 md:w-5" />
      How to start: {KIND.toLowerCase()}
    </span>
  );
}

// A: full-width card above the goal. Open in week 1, collapsed to a slim bar
// from week 2. Either partner can hide or reopen it (per user).
export function VariantATop({ week }) {
  const [open, setOpen] = useState(week === "1");
  if (!open) {
    return (
      <button type="button" onClick={() => setOpen(true)} className="mb-4 flex w-full items-center justify-between rounded-2xl border-2 border-black bg-yellow-50 px-4 py-2 text-left md:mb-6">
        <Heading small />
        <span className="flex items-center gap-1 text-xs font-bold underline">Show <ChevronDown className="h-4 w-4" /></span>
      </button>
    );
  }
  return (
    <section className={`mb-4 bg-yellow-50 p-4 md:mb-6 md:p-5 ${PANEL}`}>
      <div className="mb-3 flex items-start justify-between gap-3">
        <Heading />
        <button type="button" onClick={() => setOpen(false)} className="flex items-center gap-1 text-xs font-bold underline">
          Hide <X className="h-4 w-4" />
        </button>
      </div>
      <Steps />
      <p className="mt-3 text-xs text-black/65">Then add your goal below, so you both know what you're aiming at.</p>
    </section>
  );
}

// B: steps sit beside the goal, as the goal's companion. Week 1: side by side.
// Later: shrinks to a link under the goal that opens the steps inline.
export function VariantBGoal({ week, goal }) {
  const [open, setOpen] = useState(false);
  if (week === "1") {
    return (
      <div className="mb-4 grid gap-4 md:mb-6 md:grid-cols-[1fr_1.2fr] md:gap-6">
        <div>{goal}</div>
        <section className={`bg-yellow-50 p-4 md:p-5 ${PANEL}`}>
          <Heading small />
          <Steps className="mt-2" />
        </section>
      </div>
    );
  }
  return (
    <div className="mb-4 md:mb-6">
      {goal}
      <button type="button" onClick={() => setOpen(!open)} className="mt-2 flex items-center gap-1 text-xs font-bold underline">
        {open ? <ChevronDown className="h-4 w-4" /> : <ChevronRight className="h-4 w-4" />} How to start: {KIND.toLowerCase()}
      </button>
      {open && <Steps className="mt-2 rounded-xl border-2 border-black bg-yellow-50 p-3 pl-8" />}
    </div>
  );
}

// C: a tile in the grid like the others. Week 1: first tile, spans both
// columns, shows the first two steps with "See all steps". Later: moves to
// the end of the grid as a normal-size tile.
export function VariantCTile({ week }) {
  const [all, setAll] = useState(false);
  const first = week === "1";
  return (
    <section className={`flex flex-col gap-2 bg-yellow-50 p-4 md:p-5 ${PANEL} ${first ? "md:col-span-2" : ""}`}>
      <span className="text-xs font-bold uppercase tracking-widest">How to start</span>
      <Heading small />
      <Steps steps={all ? STEPS : STEPS.slice(0, 2)} />
      <button type="button" onClick={() => setAll(!all)} className="self-start text-sm font-bold underline">
        {all ? "Show less" : `See all ${STEPS.length} steps`}
      </button>
    </section>
  );
}

export function useStarterGuidePrototype() {
  const params = new URLSearchParams(window.location.search);
  const [variant, setVariant] = useState(params.get("variant") ?? "A");
  const [week, setWeek] = useState(params.get("week") ?? "1");
  const sync = (v, w) => {
    const p = new URLSearchParams(window.location.search);
    p.set("variant", v);
    p.set("week", w);
    window.history.replaceState({}, "", `${window.location.pathname}?${p}`);
  };
  const switcher = (
    <PrototypeSwitcher
      variants={VARIANTS}
      current={variant}
      onChange={(v) => { setVariant(v); sync(v, week); }}
      screens={WEEKS}
      screen={week}
      onScreen={(w) => { setWeek(w); sync(variant, w); }}
    />
  );
  return { variant, week, switcher };
}

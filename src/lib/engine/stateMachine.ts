import type { CaseContent, Fact, Hint, SessionState, Stage } from "./types";

function sortedStages(content: CaseContent): Stage[] {
  return [...content.stages].sort((a, b) => a.position - b.position);
}

export function createInitialState(content: CaseContent): SessionState {
  const first = sortedStages(content)[0];
  if (!first) {
    throw new Error("Case has no stages");
  }
  return { currentStageId: first.id, hintStep: 0, revealedFactIds: [] };
}

export function getCurrentStage(content: CaseContent, state: SessionState): Stage {
  const stage = content.stages.find((s) => s.id === state.currentStageId);
  if (!stage) {
    throw new Error("Current stage not found");
  }
  return stage;
}

// Stage ids up to and including the current stage.
function reachedStageIds(content: CaseContent, state: SessionState): Set<string> {
  const current = getCurrentStage(content, state);
  return new Set(
    sortedStages(content)
      .filter((s) => s.position <= current.position)
      .map((s) => s.id),
  );
}

// Everything the interviewer is allowed to know RIGHT NOW.
// Later stages, unrevealed gated facts and answer keys are never included.
export function getAllowedContext(content: CaseContent, state: SessionState) {
  const reached = reachedStageIds(content, state);
  const stage = getCurrentStage(content, state);

  const facts: Fact[] = content.facts.filter((f) => {
    if (f.stageId && !reached.has(f.stageId)) return false;
    if (f.revealMode === "on_ask") return true;
    return state.revealedFactIds.includes(f.id);
  });

  return { stage, facts, hintsUsed: state.hintStep };
}

// Gated facts in the current or earlier stages that could be revealed on request.
export function getRevealableFacts(content: CaseContent, state: SessionState): Fact[] {
  const reached = reachedStageIds(content, state);
  return content.facts.filter(
    (f) =>
      f.revealMode === "gated" &&
      !state.revealedFactIds.includes(f.id) &&
      (!f.stageId || reached.has(f.stageId)),
  );
}

export function revealFact(
  content: CaseContent,
  state: SessionState,
  factId: string,
): SessionState {
  const allowed = getRevealableFacts(content, state).some((f) => f.id === factId);
  if (!allowed) return state;
  return { ...state, revealedFactIds: [...state.revealedFactIds, factId] };
}

function hintsForCurrentStage(content: CaseContent, state: SessionState): Hint[] {
  return content.hints
    .filter((h) => h.stageId === state.currentStageId)
    .sort((a, b) => a.step - b.step);
}

// Moves the hint ladder one step. Returns the new state and the hint text (or null if none left).
export function nextHint(
  content: CaseContent,
  state: SessionState,
): { state: SessionState; hint: string | null } {
  const hints = hintsForCurrentStage(content, state);
  const next = hints[state.hintStep];
  if (!next) return { state, hint: null };
  return { state: { ...state, hintStep: state.hintStep + 1 }, hint: next.hint };
}

// Moves to the next stage in order. Resets the hint ladder.
export function advance(content: CaseContent, state: SessionState): SessionState {
  const stages = sortedStages(content);
  const index = stages.findIndex((s) => s.id === state.currentStageId);
  const next = stages[index + 1];
  if (!next) return state; // already at the last stage
  return { ...state, currentStageId: next.id, hintStep: 0 };
}

export function isFinished(content: CaseContent, state: SessionState): boolean {
  const stages = sortedStages(content);
  return stages[stages.length - 1]?.id === state.currentStageId;
}
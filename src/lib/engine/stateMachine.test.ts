import { describe, expect, it } from "vitest";
import {
  advance,
  createInitialState,
  getAllowedContext,
  getRevealableFacts,
  isFinished,
  nextHint,
  revealFact,
} from "./stateMachine";
import type { CaseContent } from "./types";

const content: CaseContent = {
  caseId: "case-1",
  stages: [
    { id: "s1", position: 1, stageType: "clarify", title: "Clarify", interviewerInstructions: null, candidateQuestion: null },
    { id: "s2", position: 2, stageType: "analysis", title: "Find the cause", interviewerInstructions: null, candidateQuestion: null },
    { id: "s3", position: 3, stageType: "recommend", title: "Recommend", interviewerInstructions: null, candidateQuestion: null },
  ],
  facts: [
    { id: "f1", stageId: "s1", topic: "price", fact: "Same as competitors.", revealMode: "on_ask" },
    { id: "f2", stageId: "s2", topic: "hidden cause", fact: "One billing counter.", revealMode: "gated" },
    { id: "f3", stageId: "s3", topic: "later fact", fact: "Only in stage 3.", revealMode: "on_ask" },
  ],
  hints: [
    { stageId: "s2", step: 1, hint: "Hint one" },
    { stageId: "s2", step: 2, hint: "Hint two" },
  ],
};

describe("state machine", () => {
  it("starts at the first stage", () => {
    expect(createInitialState(content).currentStageId).toBe("s1");
  });

  it("does not show facts from later stages", () => {
    const state = createInitialState(content);
    const ids = getAllowedContext(content, state).facts.map((f) => f.id);
    expect(ids).toEqual(["f1"]);
  });

  it("keeps the hidden cause hidden until revealed", () => {
    let state = advance(content, createInitialState(content));
    expect(getAllowedContext(content, state).facts.map((f) => f.id)).not.toContain("f2");

    state = revealFact(content, state, "f2");
    expect(getAllowedContext(content, state).facts.map((f) => f.id)).toContain("f2");
  });

  it("cannot reveal a gated fact from a later stage", () => {
    const state = createInitialState(content);
    expect(getRevealableFacts(content, state).map((f) => f.id)).not.toContain("f2");
    expect(revealFact(content, state, "f2")).toEqual(state);
  });

  it("gives hints one at a time, then runs out", () => {
    let state = advance(content, createInitialState(content));
    let result = nextHint(content, state);
    expect(result.hint).toBe("Hint one");
    result = nextHint(content, result.state);
    expect(result.hint).toBe("Hint two");
    result = nextHint(content, result.state);
    expect(result.hint).toBeNull();
  });

  it("moves stages in order and resets hints", () => {
    let state = advance(content, createInitialState(content));
    state = nextHint(content, state).state;
    state = advance(content, state);
    expect(state.currentStageId).toBe("s3");
    expect(state.hintStep).toBe(0);
  });

  it("stops at the last stage", () => {
    let state = createInitialState(content);
    state = advance(content, advance(content, state));
    expect(isFinished(content, state)).toBe(true);
    expect(advance(content, state)).toEqual(state);
  });
});
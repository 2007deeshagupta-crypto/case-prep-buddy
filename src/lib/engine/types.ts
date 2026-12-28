export type StageType =
  | "clarify"
  | "structure"
  | "analysis"
  | "quant"
  | "brainstorm"
  | "recommend";

export type Stage = {
  id: string;
  position: number;
  stageType: StageType;
  title: string;
  interviewerInstructions: string | null;
  candidateQuestion: string | null;
};

export type Fact = {
  id: string;
  stageId: string | null;
  topic: string;
  fact: string;
  revealMode: "on_ask" | "gated";
};

export type Hint = {
  stageId: string | null;
  step: number;
  hint: string;
};

export type CaseContent = {
  caseId: string;
  stages: Stage[];
  facts: Fact[];
  hints: Hint[];
};

export type SessionState = {
  currentStageId: string;
  hintStep: number;
  revealedFactIds: string[];
};
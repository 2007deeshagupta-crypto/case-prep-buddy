export default function Filters({
  caseTypes,
  industries,
  selected,
}: {
  caseTypes: string[];
  industries: string[];
  selected: { difficulty?: string; caseType?: string; industry?: string };
}) {
  const selectClass = "w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm";

  return (
    <form method="get" className="mt-6 grid gap-3 sm:grid-cols-4">
      <select name="difficulty" defaultValue={selected.difficulty ?? ""} className={selectClass}>
        <option value="">All difficulties</option>
        <option value="easy">Easy</option>
        <option value="medium">Medium</option>
        <option value="hard">Hard</option>
      </select>

      <select name="caseType" defaultValue={selected.caseType ?? ""} className={selectClass}>
        <option value="">All case types</option>
        {caseTypes.map((name) => (
          <option key={name} value={name}>
            {name}
          </option>
        ))}
      </select>

      <select name="industry" defaultValue={selected.industry ?? ""} className={selectClass}>
        <option value="">All industries</option>
        {industries.map((name) => (
          <option key={name} value={name}>
            {name}
          </option>
        ))}
      </select>

      <div className="flex gap-2">
        <button
          type="submit"
          className="rounded-lg bg-black px-4 py-2 text-sm font-medium text-white"
        >
          Apply
        </button>
        <a
          href="/learn"
          className="rounded-lg border border-gray-300 px-4 py-2 text-sm text-gray-700"
        >
          Clear
        </a>
      </div>
    </form>
  );
}
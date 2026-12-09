// A summary of the user's answers, e.g.  "goal: Video games".
export default function AnswerChips({ questions, answers }) {
  return (
    <div className="chips-row">
      {questions.map((q) => {
        const option = q.options.find((o) => o.value === answers[q.id])
        return (
          <span key={q.id} className="answer-chip" title={q.text}>
            <span className="chip-key">{q.id}:</span>
            <span className="capitalize-first">{option ? option.label : '—'}</span>
          </span>
        )
      })}
    </div>
  )
}

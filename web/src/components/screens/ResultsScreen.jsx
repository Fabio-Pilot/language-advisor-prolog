import { useState } from 'react'
import Verdict from '../results/Verdict.jsx'
import AnswerChips from '../results/AnswerChips.jsx'
import RankItem from '../results/RankItem.jsx'

// Shows what Prolog concluded: the verdict and the full ranking, where
// each language can be opened to see why it was (or was not) chosen.
export default function ResultsScreen({ result, questions, answers, onRestart, onShowTree }) {
  const { perfect, ranking } = result

  // The recommended languages: the perfect matches, or the closest one
  // (first of the ranking) when no language matches every answer.
  const chosen = perfect.length > 0 ? perfect : [ranking[0].id]
  const [open, setOpen] = useState(chosen)

  const nameOf = (id) => ranking.find((item) => item.id === id).name

  function toggle(id) {
    setOpen(open.includes(id) ? open.filter((x) => x !== id) : [...open, id])
  }

  return (
    <div className="results-stack">
      <section className="card verdict-card" aria-label="Verdict">
        <Verdict perfect={perfect} ranking={ranking} nameOf={nameOf} total={questions.length} />
        <AnswerChips questions={questions} answers={answers} />
      </section>

      <section className="card ranking-card" aria-label="Compatibility ranking">
        <div className="ranking-header">
          <div>
            <h2 className="ranking-title">Compatibility ranking</h2>
            <p className="ranking-subtitle">
              Select a language to see why it was (or was not) recommended.
            </p>
          </div>
          <span className="ranking-count">{ranking.length} languages</span>
        </div>

        <ol className="ranking-list">
          {ranking.map((item, position) => (
            <RankItem
              key={item.id}
              item={item}
              position={position + 1}
              recommended={chosen.includes(item.id)}
              isOpen={open.includes(item.id)}
              onToggle={() => toggle(item.id)}
            />
          ))}
        </ol>
      </section>

      <div className="results-footer">
        <button type="button" className="btn btn-secondary btn-large" onClick={onShowTree}>
          See how Prolog reasoned →
        </button>
        <button type="button" className="btn btn-primary btn-large" onClick={onRestart}>
          New consultation ↻
        </button>
      </div>
    </div>
  )
}

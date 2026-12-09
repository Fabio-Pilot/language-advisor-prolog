import { useState } from 'react'
import useKeyboardShortcuts from '../../hooks/useKeyboardShortcuts.js'
import ProgressBar from '../quiz/ProgressBar.jsx'
import OptionCard from '../quiz/OptionCard.jsx'

// Shows the questions one at a time. The questions and their options
// come from Prolog (question/3 and option_label/3 facts).
// Keyboard: number keys choose an option, Backspace goes back.
export default function QuizScreen({ questions, onFinish }) {
  const [index, setIndex] = useState(0)
  const [answers, setAnswers] = useState({})

  const question = questions[index]

  function choose(value) {
    const updated = { ...answers, [question.id]: value }
    setAnswers(updated)
    if (index + 1 < questions.length) {
      setIndex(index + 1)
    } else {
      onFinish(updated)
    }
  }

  function back() {
    if (index > 0) setIndex(index - 1)
  }

  useKeyboardShortcuts((event) => {
    const number = Number(event.key)
    if (number >= 1 && number <= question.options.length) {
      choose(question.options[number - 1].value)
    } else if (event.key === 'Backspace') {
      back()
    }
  })

  return (
    <section className="card quiz-card" aria-label="Questions">
      <ProgressBar current={index + 1} total={questions.length} />

      {/* The key makes React rebuild this block, replaying its animation. */}
      <div className="question-stage" key={question.id}>
        <h2 className="question-title">{question.text}</h2>

        <div className="options-list">
          {question.options.map((option, i) => (
            <OptionCard
              key={option.value}
              number={i + 1}
              label={option.label}
              selected={answers[question.id] === option.value}
              onChoose={() => choose(option.value)}
            />
          ))}
        </div>
      </div>

      <div className="quiz-footer">
        <button type="button" className="btn btn-secondary" onClick={back} disabled={index === 0}>
          ← Back
        </button>
        <span className="keyboard-hint">
          Press 1–{question.options.length} to answer · Backspace to go back
        </span>
      </div>
    </section>
  )
}

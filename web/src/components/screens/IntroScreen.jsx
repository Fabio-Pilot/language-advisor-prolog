// Welcome card, styled like a code editor window.
export default function IntroScreen({ questionCount, onStart }) {
  return (
    <section className="card intro-card" aria-label="Introduction">
      <div className="editor-bar" aria-hidden="true">
        <span className="dot dot-1"></span>
        <span className="dot dot-2"></span>
        <span className="dot dot-3"></span>
        <span className="editor-tab">advisor.pl</span>
      </div>

      <div className="intro-body">
        <p className="intro-kicker">Expert System Consultation</p>
        <h1 className="intro-title">
          Which programming language should you learn?
          <span className="cursor" aria-hidden="true"></span>
        </h1>
        <p className="intro-desc">
          Answer {questionCount} quick questions and a Prolog expert system will reason about
          your goals, rank the languages it knows and explain every conclusion.
        </p>
        <div className="intro-actions">
          <button type="button" className="btn btn-primary btn-large" onClick={onStart}>
            Start consultation →
          </button>
        </div>
      </div>
    </section>
  )
}

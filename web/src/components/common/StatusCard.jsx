// Card shown while waiting for Prolog (loading, reasoning...).
export default function StatusCard({ title, text }) {
  return (
    <section className="card status-card" aria-live="polite">
      <div className="terminal-spinner" aria-hidden="true">?-</div>
      <h2 className="status-title">{title}</h2>
      <p className="status-subtext">{text}</p>
    </section>
  )
}

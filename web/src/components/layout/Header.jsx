// Top bar: the "?-" prompt logo, the name and the engine badge.
export default function Header() {
  return (
    <header className="site-header">
      <div className="brand">
        <span className="brand-prompt" aria-hidden="true">?-</span>
        <span className="brand-name">Language Advisor</span>
      </div>
      <span className="brand-badge">SWI-Prolog</span>
    </header>
  )
}

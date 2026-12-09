// One answer button: its number (keyboard shortcut), the label sent by
// Prolog and an arrow.
export default function OptionCard({ number, label, selected, onChoose }) {
  return (
    <button
      type="button"
      className={'option-card' + (selected ? ' is-selected' : '')}
      onClick={onChoose}
    >
      <span className="option-index">{number}</span>
      <span className="option-label">
        <span className="capitalize-first">{label}</span>
      </span>
      <span className="option-arrow" aria-hidden="true">→</span>
    </button>
  )
}

// A titled list of sentences computed by Prolog:
//   kind "yes" -> reasons   (explanation/2)
//   kind "no"  -> drawbacks (drawbacks/2)
export default function ReasonColumn({ kind, title, items, emptyText }) {
  const icon = kind === 'yes' ? '+' : '−'

  return (
    <div>
      <h3 className={`reason-heading reason-heading--${kind}`}>{title}</h3>
      {items.length === 0 ? (
        <p className="reason-empty">{emptyText}</p>
      ) : (
        <ul className="reason-list">
          {items.map((text) => (
            <li key={text} className={`reason-item reason-item--${kind}`}>
              <span className="reason-icon" aria-hidden="true">{icon}</span>
              <span>{text}</span>
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}

import ReasonColumn from './ReasonColumn.jsx'

// One language of the ranking: position, name, percentage bar and, when
// open, the reasons and drawbacks computed by Prolog.
export default function RankItem({ item, position, recommended, isOpen, onToggle }) {
  const color = item.percent === 100 ? 'green' : item.percent >= 60 ? 'amber' : 'grey'
  const detailsId = `details-${item.id}`

  return (
    <li
      className={
        'rank-item' + (recommended ? ' is-recommended' : '') + (isOpen ? ' is-expanded' : '')
      }
    >
      <button
        type="button"
        className="rank-trigger"
        onClick={onToggle}
        aria-expanded={isOpen}
        aria-controls={detailsId}
      >
        <span className="rank-position">#{position}</span>
        <span className="rank-name-group">
          <span className="rank-name">{item.name}</span>
          {recommended && <span className="recommended-pill">recommended</span>}
        </span>
        <span className="rank-bar-wrap" aria-hidden="true">
          <span
            className={`rank-bar-fill bar-fill--${color}`}
            style={{ width: `${item.percent}%` }}
          />
        </span>
        <span className="rank-percent">{item.percent}%</span>
        <span className="rank-chevron" aria-hidden="true">▾</span>
      </button>

      <div className={'rank-details-wrap' + (isOpen ? ' is-open' : '')} id={detailsId}>
        <div className="rank-details" aria-hidden={!isOpen}>
          <ReasonColumn
            kind="yes"
            title={`Why ${item.name}`}
            items={item.reasons}
          />
          <ReasonColumn
            kind="no"
            title={`Why not ${item.name}`}
            items={item.drawbacks}
            emptyText="Nothing: it matches all your answers."
          />
        </div>
      </div>
    </li>
  )
}

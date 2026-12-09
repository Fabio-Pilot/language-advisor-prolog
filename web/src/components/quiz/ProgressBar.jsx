// "Question 2 of 5" with a percentage and a filled bar.
export default function ProgressBar({ current, total }) {
  const percent = Math.round(((current - 1) / total) * 100)

  return (
    <>
      <div className="progress-header">
        <span className="progress-label">
          Question {current} of {total}
        </span>
        <span className="progress-percent">{percent}%</span>
      </div>
      <div className="progress-track" aria-hidden="true">
        <div className="progress-fill" style={{ width: `${percent}%` }} />
      </div>
    </>
  )
}

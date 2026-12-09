// One branch of the search tree: the candidate Prolog tried (X = ...),
// the criteria it checked from left to right, and how the branch ended:
// success, or backtracking at the first criterion that failed.
export default function TreeBranch({ branch, order }) {
  const success = branch.result === 'success'
  const last = branch.steps[branch.steps.length - 1]

  return (
    <li
      className={'tree-branch' + (success ? ' tree-branch--success' : '')}
      style={{ animationDelay: `${order * 70}ms` }}
    >
      <div className="branch-line">
        <span className="branch-binding">
          X = <strong>{branch.name}</strong>
        </span>

        <span className="branch-steps">
          {branch.steps.map((step) => (
            <span key={step.criterion} className="branch-step-group">
              <span className="step-link" aria-hidden="true" />
              <span className={`step step--${step.outcome}`} title={step.text}>
                {step.criterion}
              </span>
            </span>
          ))}
          <span className="step-link" aria-hidden="true" />
          <span className={`branch-end branch-end--${branch.result}`}>
            {success ? 'success' : '↩ backtrack'}
          </span>
        </span>
      </div>

      <p className="branch-note">
        {success ? 'Every criterion is satisfied: this language is recommended.' : last.text}
      </p>
    </li>
  )
}

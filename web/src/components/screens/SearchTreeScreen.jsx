import TreeBranch from '../tree/TreeBranch.jsx'

// Shows the search tree Prolog explored to answer ?- recommend(X):
// one branch per candidate, in the order Prolog tried them. The tree is
// built in Prolog (search_tree.pl); this screen only draws it.
export default function SearchTreeScreen({ tree, onBack }) {
  const successes = tree.filter((b) => b.result === 'success').length
  const backtracks = tree.length - successes

  return (
    <section className="card tree-card" aria-label="Search tree">
      <div className="tree-header">
        <h1 className="tree-title">How Prolog reasoned</h1>
        <p className="tree-subtitle">
          Prolog tries each language in order (depth-first search). For each one it checks the
          criteria from left to right. At the first criterion that fails, the branch fails and
          Prolog backtracks to try the next language. Hover a criterion to see why.
        </p>
        <div className="tree-stats">
          <span className="tree-stat">{tree.length} candidates</span>
          <span className="tree-stat tree-stat--success">
            {successes} {successes === 1 ? 'success' : 'successes'}
          </span>
          <span className="tree-stat tree-stat--fail">{backtracks} backtracks</span>
        </div>
      </div>

      <div className="tree">
        <code className="tree-root">?- recommend(X).</code>
        <ol className="tree-branches">
          {tree.map((branch, i) => (
            <TreeBranch key={branch.id} branch={branch} order={i} />
          ))}
        </ol>
      </div>

      <div className="tree-footer">
        <button type="button" className="btn btn-secondary" onClick={onBack}>
          ← Back to results
        </button>
      </div>
    </section>
  )
}

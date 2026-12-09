// Shown when the Prolog server cannot be reached or returns an error.
export default function ErrorScreen({ message, onRetry }) {
  return (
    <section className="card error-card" role="alert">
      <div className="error-code" aria-hidden="true">! ERROR</div>
      <h2 className="error-title">Could not complete consultation</h2>
      <p className="error-message">
        {message} Make sure the Prolog server is running (<code>?- [server].</code> in
        SWI-Prolog).
      </p>
      <div className="error-actions">
        <button type="button" className="btn btn-primary" onClick={onRetry}>
          Retry
        </button>
      </div>
    </section>
  )
}

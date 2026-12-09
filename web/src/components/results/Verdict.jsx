// The headline of the results: one perfect language, several perfect
// languages, or the closest one when none matches every answer.
export default function Verdict({ perfect, ranking, nameOf, total }) {
  if (perfect.length === 1) {
    return (
      <>
        <div className="verdict-eyebrow">I recommend</div>
        <h1 className="verdict-title">{nameOf(perfect[0])}</h1>
        <p className="verdict-subtext">It matches all {total} of your answers.</p>
      </>
    )
  }

  if (perfect.length > 1) {
    return (
      <>
        <div className="verdict-eyebrow">These languages match all your answers</div>
        <h1 className="verdict-title">{perfect.map(nameOf).join(', ')}</h1>
        <p className="verdict-subtext">Open each one below to compare them.</p>
      </>
    )
  }

  const closest = ranking[0]
  return (
    <>
      <div className="verdict-eyebrow">The closest match is</div>
      <h1 className="verdict-title">
        {closest.name} · {closest.percent}%
      </h1>
      <p className="verdict-subtext">
        No language matches all your answers. See below what it is missing.
      </p>
    </>
  )
}

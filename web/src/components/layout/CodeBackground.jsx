import { memo } from 'react'

// Animated background: Prolog / code symbols that drift slowly and fade
// in and out. It is purely decorative, so it is hidden from screen readers.

const SYMBOLS = [
  { text: '{ }', top: '8%', left: '6%', delay: '0s', duration: '22s' },
  { text: '?-', top: '14%', left: '84%', delay: '-4s', duration: '26s' },
  { text: '=>', top: '28%', left: '14%', delay: '-8s', duration: '24s' },
  { text: '</>', top: '34%', left: '90%', delay: '-2s', duration: '28s' },
  { text: ':-', top: '52%', left: '5%', delay: '-11s', duration: '25s' },
  { text: '[ ]', top: '60%', left: '86%', delay: '-6s', duration: '21s' },
  { text: ';', top: '76%', left: '12%', delay: '-14s', duration: '27s' },
  { text: '()', top: '82%', left: '78%', delay: '-9s', duration: '23s' },
]

function CodeBackground() {
  return (
    <div className="code-bg" aria-hidden="true">
      {SYMBOLS.map((s) => (
        <span
          key={s.text}
          className="code-symbol"
          style={{
            top: s.top,
            left: s.left,
            animationDelay: s.delay,
            animationDuration: s.duration,
          }}
        >
          {s.text}
        </span>
      ))}
    </div>
  )
}

// memo: the background has no props, so React never needs to redraw it
// when the screens change (that would restart the animations).
export default memo(CodeBackground)

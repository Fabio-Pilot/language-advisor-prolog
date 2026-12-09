import { useEffect } from 'react'

// Calls handler(event) on every key press while the component is shown.
// The listener is replaced on every render, so the handler always sees
// the current state of the component that uses it.
export default function useKeyboardShortcuts(handler) {
  useEffect(() => {
    window.addEventListener('keydown', handler)
    return () => window.removeEventListener('keydown', handler)
  })
}

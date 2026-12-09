// Calls to Prolog. All the knowledge and the reasoning live in Prolog:
// this page only asks and shows the answers.
//
// Prolog can answer in two ways:
//   - 'server':  the Prolog HTTP server (server.pl) is running, as when
//                the project is run locally with  swipl server.pl
//   - 'browser': there is no server (the published static page), so
//                SWI-Prolog runs inside the browser (prologInBrowser.js)
// The first request decides which one is used.

import { questionsInBrowser, recommendationInBrowser } from './prologInBrowser.js'

let mode = null

export async function fetchQuestions() {
  try {
    const response = await fetch('/api/questions')
    if (!response.ok) throw new Error('No Prolog server')
    const data = await response.json()
    mode = 'server'
    return data.questions
  } catch {
    mode = 'browser'
    return questionsInBrowser()
  }
}

export async function fetchRecommendation(answers) {
  const data = mode === 'server' ? await recommendOnServer(answers) : await recommendationInBrowser(answers)
  if (data.error) throw new Error(data.error)
  return data
}

async function recommendOnServer(answers) {
  const response = await fetch('/api/recommend', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(answers),
  })
  if (!response.ok) throw new Error('The Prolog server did not answer.')
  return response.json()
}

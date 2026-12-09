// Calls to the Prolog server. All the knowledge and the reasoning live
// in Prolog: this page only asks and shows the answers.

export async function fetchQuestions() {
  const response = await fetch('/api/questions')
  if (!response.ok) throw new Error('The Prolog server did not answer.')
  const data = await response.json()
  return data.questions
}

export async function fetchRecommendation(answers) {
  const response = await fetch('/api/recommend', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(answers),
  })
  if (!response.ok) throw new Error('The Prolog server did not answer.')
  const data = await response.json()
  if (data.error) throw new Error(data.error)
  return data
}

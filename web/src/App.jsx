import { useEffect, useState } from 'react'
import { fetchQuestions, fetchRecommendation } from './api/advisorApi.js'
import CodeBackground from './components/layout/CodeBackground.jsx'
import Header from './components/layout/Header.jsx'
import Footer from './components/layout/Footer.jsx'
import StatusCard from './components/common/StatusCard.jsx'
import IntroScreen from './components/screens/IntroScreen.jsx'
import QuizScreen from './components/screens/QuizScreen.jsx'
import ResultsScreen from './components/screens/ResultsScreen.jsx'
import ErrorScreen from './components/screens/ErrorScreen.jsx'
import SearchTreeScreen from './components/screens/SearchTreeScreen.jsx'

// The page goes through these screens:
//   loading -> intro -> quiz -> thinking -> results <-> tree
// and 'error' if the Prolog server cannot be reached.
// App only decides which screen is shown and talks to the API;
// every screen lives in components/screens.
export default function App() {
  const [screen, setScreen] = useState('loading')
  const [questions, setQuestions] = useState([])
  const [answers, setAnswers] = useState({})
  const [result, setResult] = useState(null)
  const [error, setError] = useState('')

  // Load the questions from Prolog when the page opens.
  useEffect(() => {
    loadQuestions()
  }, [])

  // Every new screen starts at the top of the page.
  useEffect(() => {
    window.scrollTo(0, 0)
  }, [screen])

  function loadQuestions() {
    setScreen('loading')
    fetchQuestions()
      .then((qs) => {
        setQuestions(qs)
        setScreen('intro')
      })
      .catch(showError)
  }

  function showError(err) {
    setError(err.message)
    setScreen('error')
  }

  // Called by the quiz when the last question has been answered.
  function finish(finalAnswers) {
    setAnswers(finalAnswers)
    setScreen('thinking')
    fetchRecommendation(finalAnswers)
      .then((data) => {
        setResult(data)
        setScreen('results')
      })
      .catch(showError)
  }

  function restart() {
    setAnswers({})
    setResult(null)
    setScreen('quiz')
  }

  return (
    <div className="app-shell">
      <CodeBackground />
      <Header />

      <main className="main-content">
        {screen === 'loading' && (
          <StatusCard title="Loading…" text="Asking Prolog for the questions." />
        )}

        {screen === 'intro' && (
          <IntroScreen questionCount={questions.length} onStart={() => setScreen('quiz')} />
        )}

        {screen === 'quiz' && <QuizScreen questions={questions} onFinish={finish} />}

        {screen === 'thinking' && (
          <StatusCard
            title="Reasoning…"
            text="Prolog is checking which languages satisfy your answers."
          />
        )}

        {screen === 'results' && (
          <ResultsScreen
            result={result}
            questions={questions}
            answers={answers}
            onRestart={restart}
            onShowTree={() => setScreen('tree')}
          />
        )}

        {screen === 'tree' && (
          <SearchTreeScreen tree={result.tree} onBack={() => setScreen('results')} />
        )}

        {screen === 'error' && <ErrorScreen message={error} onRetry={loadQuestions} />}
      </main>

      <Footer />
    </div>
  )
}

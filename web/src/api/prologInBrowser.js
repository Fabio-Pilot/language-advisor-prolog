// Runs the advisor's Prolog code INSIDE the browser, with SWI-Prolog
// compiled to WebAssembly. It is used when there is no Prolog server
// (for example, on the published static page).
//
// It loads exactly the same .pl files as server.pl and calls the same
// predicates of api.pl, so the answers are identical to the server's.

// The Prolog files of the project, included in the page as plain text.
import knowledgeBase from '../../../knowledge_base.pl?raw'
import rules from '../../../rules.pl?raw'
import scoring from '../../../scoring.pl?raw'
import explanation from '../../../explanation.pl?raw'
import searchTree from '../../../search_tree.pl?raw'
import questions from '../../../questions.pl?raw'
import api from '../../../api.pl?raw'

const FILES = {
  'knowledge_base.pl': knowledgeBase,
  'rules.pl': rules,
  'scoring.pl': scoring,
  'explanation.pl': explanation,
  'search_tree.pl': searchTree,
  'questions.pl': questions,
  'api.pl': api,
}

let prologReady = null

// Starts SWI-Prolog once (it is several MB, so it is only downloaded when
// it is really needed) and consults every file.
function startProlog() {
  if (!prologReady) {
    prologReady = import('swipl-wasm/dist/swipl/swipl-bundle.js').then(async (module) => {
      const SWIPL = module.default
      const swipl = await SWIPL({ arguments: ['-q'] })
      for (const [name, text] of Object.entries(FILES)) {
        swipl.FS.writeFile(`/${name}`, text)
        swipl.prolog.query(`consult('/${name}')`).once()
      }
      swipl.prolog.query('use_module(library(json))').once()
      return swipl
    })
  }
  return prologReady
}

// Runs a goal that binds J to a JSON term, and returns it as a JS object.
async function queryJson(goal) {
  const swipl = await startProlog()
  const result = swipl.prolog
    .query(`${goal}, with_output_to(string(Text), json_write(current_output, J, [width(0)]))`)
    .once()
  if (!result || result.error || result.success === false || !result.Text) {
    throw new Error('Prolog could not answer the query.')
  }
  const text = typeof result.Text === 'string' ? result.Text : result.Text.v
  return JSON.parse(text)
}

// A JS string written as a quoted Prolog atom: games -> 'games'
const atom = (value) => `'${String(value).replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`

export async function questionsInBrowser() {
  const data = await queryJson('questions_json(J)')
  return data.questions
}

export async function recommendationInBrowser(answers) {
  // {goal: 'games', ...}  ->  [goal='games', ...]
  const list = Object.entries(answers)
    .map(([id, value]) => `${atom(id)}=${atom(value)}`)
    .join(', ')
  return queryJson(`A = [${list}], ( valid_answers(A) -> advise(A, J) ; error_json(J) )`)
}

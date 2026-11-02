#import "@preview/charged-ieee:0.1.4": *

#show: ieee.with(
  title: [KC1 --- Annotated Bibliography \ Large-Scale Tool Retrieval for LLM Agents],
  authors: (
    (
      name: "Adrian Valcarcel-Schott",
      organization: [Kennesaw State University],
      location: [Georgia, United States],
      email: "avalcarc@students.kennesaw.edu",
    ),
  ),
  index-terms: ("LLM",), // TODO
  bibliography: bibliography("refs.yml", full: true),
)

These five papers examine how an LLM can select and use tools as the available toolset grows and tasks become more complex. HuggingGPT uses an LLM to coordinate specialist models. Gorilla improves the accuracy of individual API calls by grounding them in documentation, while ToolLLM trains and evaluates a model on multi-step tool use. AnyTool tackles search across a large API catalog and retries after failures. Re-Invoke focuses more narrowly on retrieval, improving tool matching without labeled query-tool pairs. Together, the papers move from planning and calling tools towards finding the right tools at scale. They also expose recurring challenges: inference cost, evaluation quality, and reliable execution.

= Paper Notes

#let pcite = paper => {
  set text(0.9em)
  set par(hanging-indent: 2.8em)
  cite(paper, form: "full")
  v(1em)
}

== HuggingGPT

#pcite(<shen2023-hugginggpt>)

/ Contribution: Proposes using an LLM as a controller that delegates tasks to specialist models, enabling complex, multimodal requests to be handled through model cooperation.

/ Method: ChatGPT turns a user request into structured tasks with IDs, dependencies, and arguments. It selects candidate models from Hugging Face that match each task, ranking them by downloads; Tasks with no dependencies can run in parallel. Results are passed back to the controller, which summarizes them for the user.

/ Limitation: The authors note several limitations: reliance on the controller's planning, repeated LLM calls and resulting latency, context-length limits, and difficulty following the required output format.

== Gorilla

#pcite(<patil2024-gorilla>)

/ Contribution: Introduces a fine-tuned model intended to generate more accurate API calls with fewer hallucinations, including when API documentation changes.

/ Method: The authors build APIBench from Torch Hub, TensorFlow Hub, and Hugging Face model cards, then use self-instruct to generate instruction–API pairs and fine-tune a LLaMA-7B model. In retrieval-aware training, documentation is appended to the user prompt. At inference, a retriever can supply current API documentation; AST subtree matching checks whether generated calls match known APIs.

/ Limitation: The evaluation focuses on producing a single API call for machine-learning APIs, rather than executing multi-step tool workflows. Retrieval quality also matters: the authors report that a non-optimal retriever can hurt performance.


== ToolLLM

#pcite(<qin2024-toolllm>)

/ Contribution: Provides an end-to-end framework for training and evaluating tool-using LLMs, including a large real-API dataset, an API retriever, and the ToolLLaMA model.

/ Method: ToolBench covers 16,464 RapidAPI APIs and includes both single- and multi-tool instructions. ChatGPT generates instructions and solution paths using real API responses. To find workable paths, the authors use depth-first search-based decision trees (DFSDT): the model can abandon a failing path and try alternatives. They fine-tune LLaMA-2 7B on successful paths and evaluate with ToolEval's pass-rate and pairwise win-rate measures.

/ Limitation: ToolEval is an LLM judge, and the paper notes that humans can disagree when comparing valid tool-use paths. AnyTool later points out that ToolEval's protocol can count some attempts that give up on unsolvable instructions as successful.


== AnyTool

#pcite(<du2024-anytool>)

/ Contribution: Presents a training-free GPT-4 agent for retrieving and using APIs from a pool of more than 16,000, while also proposing a revised evaluation protocol for tool-use success.

/ Method: Its retriever divides the API registry into meta-agent, category-agent, and tool-agent levels. The selected APIs are passed to a solver, which uses function calling and DFSDT to attempt the task. If the attempt fails, the system uses the failure reason and attempt history to search for a revised set of APIs, then retries. Unlike ToolLLM's evaluation, AnyTool manually filters out queries that cannot be solved with the available APIs.

/ Limitation: The system depends on GPT-4 and has substantial reported token and call usage. The authors say extremely complex cases are not verified; they also note unstable server response times.


== Re-Invoke

#pcite(<chen-2024-reinvoke>)

/ Contribution: Improves tool retrieval without labeled query–tool pairs, especially when a user query contains several intents or distracting context.

/ Method: Offline, an LLM generates ten synthetic user queries for each tool document and appends before indexing. At query time, another LLM extracts the distinct tool-related intents from a user request. The system embeds the intents and expanded documents, scores tools for each intent, and combines the rankings to select candidates. Unlike AnyTool's agent-based exploration, Re-Invoke improves document and query representations to make similarity ranking more effective.

/ Limitation: Intent extraction adds an LLM call at inference time, and the quality of the synthetic queries affects retrieval. The authors report that the system still struggles to distinguish similar tools and to retrieve effectively when documentation lacks API or parameter details.

== AI Usage

LLMs were used to help with finding and evaluating paper relevance, and to evaluate my own understanding of the paper. LLMs were also used to check for grammar and spelling mistakes.

/ Tool: OpenCode + GPT-6 Luna

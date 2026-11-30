#import "@preview/charged-ieee:0.1.4": *

#show: ieee.with(
  title: [KC2 --- Review Paper \ Large-Scale Tool Retrieval for LLM Agents],
  authors: (
    (
      name: "Adrian Valcarcel-Schott",
      organization: [Kennesaw State University],
      location: [Georgia, United States],
      email: "avalcarc@students.kennesaw.edu",
    ),
  ),
  bibliography: bibliography("refs.yml", full: true),
)

= The problem

An LLM agent can only use an API if it first identifies a tool that can help with the user's request.

As the tool catalog grows, selecting relevant tools becomes difficult. Providing a comprehensive list of tool descriptions in the prompt may exceed an LLM's context limit. Even when the descriptions fit, models may struggle to use relevant information in long contexts. Requests can also contain background details that obscure one or more underlying tool-use intents. Re-Invoke identifies these as challenges to retrieving tools from large toolsets @chen-2024-reinvoke. AnyTool and ToolLLM demonstrate the scale of the setting, working with catalogs containing more than 16,000 APIs @qin2024-toolllm @du2024-anytool.

Tool retrieval is distinct from generating a valid API call or completing a multi-step task. A system may retrieve a relevant tool but still use the wrong parameters, or fail when a sequence of calls is required. The papers reviewed here address different parts of this broader problem. Gorilla @patil2024-gorilla grounds API-call generation in documentation, while AnyTool @du2024-anytool and ToolLLM @qin2024-toolllm consider tool use across large catalogs and complex tasks. HuggingGPT @shen2023-hugginggpt also uses an LLM controller to decompose requests into dependent tasks and select specialist models, but focuses on model coordination rather than retrieval across a large API catalog. Re-Invoke @chen-2024-reinvoke focuses on retrieving candidate tools, including for requests with multiple intents, without labeled query-tool training pairs.

This paper examines how Re-Invoke changes tool and query representations to improve retrieval, what evidence supports the approach, and when its additional processing is worth the cost.

= How it works

#figure(
  image("assets/reinvoke-fig-2.png"),
  caption: [
    An overview of Re-Invoke for tool retrieval tasks. (*Top*) A query generator generates diverse synthetic queries from the tool documents and each synthetic query is concatenated with the tool document to create multiple copies of the expanded tool document. (*Bottom*) An intent extractor synthesizes multiple underlying intents from the user queries in order to retrieve the relevant tools. From @chen-2024-reinvoke[p. 4707]
  ],
  scope: "parent",
  placement: auto,
)<reinvoke-fig-2>

Given a user request $Q$ and a collection of tool documents $D = { d_1, ..., d_N }$, Re-Invoke returns the top $k$ documents that are most relevant to the request. Each document describes a tool's intended use. The retrieved documents identify candidate tools for a downstream agent; Re-Invoke ranks them, but does not call them or ensure that they can complete the request @chen-2024-reinvoke. It improves the match between requests and tools in two ways: it augments tool documents with synthetic user queries and it extracts tool-related intents from the user's request. The authors evaluate Re-Invoke with both sparse BM25 and dense-embedding retrieval.

The retrieval backend determines how a request is matched to a tool. With sparse BM25 retrieval, matching depends on shared terms between the intent and tool document. With dense retrieval, an embedding model represents both as vectors, and their similarity reflects semantic as well as lexical relationships. Re-Invoke evaluates its document expansion and intent-based ranking with both retrieval approaches; the ranking procedure uses the resulting relevance scores @chen-2024-reinvoke.

== Offline document expansion

For each tool document, Re-Invoke prompts a language model to generate ten diverse synthetic user queries that the tool could handle. The authors' prompt asks for realistic, sufficiently complex queries that include the API's required parameters. Each generated query is appended to the original document to create a separate augmented copy. The copies provide examples of how a user might describe the tool's function, rather than relying only on the wording of its documentation. For dense retrieval, Re-Invoke embeds these copies and averages the resulting vectors to represent the tool. This expansion gives the retriever several examples of ways a user might describe the tool's capability, even when the documentation itself uses different wording @chen-2024-reinvoke.

== Query-time intent extraction

At query time, Re-Invoke prompts a language model to extract the underlying tool-related intent or intents from the user's request. The prompt asks the model to preserve the user's request while separating distinct intents and removing background context that is not relevant to tool use. For example, the request shown in @reinvoke-fig-2 is separated into two tool needs: booking a flight to New York City and renting a sedan there. Re-Invoke represents these as separate requests, embeds each one, and compares them with the tool representations prepared during indexing @chen-2024-reinvoke.

== Ranking and selection

For each extracted intent, Re-Invoke computes a score for every tool representation --- using embedding similarity for dense retrieval or term-based relevance for BM25 --- then ranks the tools by those scores. It represents each tool's result as a tuple: first the tool's reversed rank for that intent, then its similarity score. The reversed rank gives stronger matches larger values, and the similarity score breaks ties. Re-Invoke assigns each tool its best tuple across all extracted intents, then returns the top $k$ tools by that ordering. This lets a tool rank highly if it is strongly relevant to any one intent, rather than requiring it to match the whole request @chen-2024-reinvoke.

For example, suppose a request produces two intents: "book a flight" and "find a restaurant." Consider three candidate tools: Flight, Rental Car, and Restaurant. @example-table shows hypothetical similarity scores for each intent.

#figure(
  table(
    columns: (3fr, 3fr, 3fr, 2fr, 2fr),
    stroke: none,
    align: center,
    table.hline(),
    table.header(
      [*Candidate Tool*], [*Flight score (rank)*], [*Restaurant score (rank)*], [*Best tuple*], [*In top two?*]
    ),
    table.hline(),
    [Flight], [0.90 (3)], [0.30 (1)], [(3, 0.90)], [Yes],
    [Rental Car], [0.55 (2)], [0.40 (2)], [(2, 0.55)], [No],
    [Restaurant], [0.20 (1)], [0.85 (3)], [(3, 0.85)], [Yes],
  ),
  caption: [Illustrative similarity scores for three candidate tools.],
  scope: "parent",
  placement: auto,
)<example-table>

With these three candidates, the strongest match for an intent receives reversed rank 3, the next receives 2, and the weakest receives 1. Flight's best tuple is $(3, 0.90)$, Restaurant's is $(3, 0.85)$, and Rental Car's is $(2, 0.55)$. With $k = 2$, Re-Invoke returns Flight and Restaurant. The two tools tie on reversed rank, so their similarity scores determine their order.

The downstream agent can then use the retrieved candidates in its tool-calling process.

Together, document expansion and intent extraction address two different mismatches: tool documentation may not resemble user language, and a complex request may combine distinct tool needs or bury them in context. The method depends on the generated queries and extracted intents producing useful representations. The authors report that similar tools can still be confused, and that missing API or parameter details can make intended tool usage difficult to infer @chen-2024-reinvoke.

= Evidence

Re-Invoke evaluates retrieval on ToolBench and ToolE, using nDCG\@5, which measures how highly relevant tools appear in the ranked results. The authors compare it with sparse BM25 retrieval and dense retrieval using Vertex AI text embeddings, with and without Re-Invoke's query-generation and intent-extraction components. They also tested different language models for generating synthetic queries and extracting intents. This lets them ask both whether Re-Invoke improves retrieval over ordinary ranking and whether its method depends on a particular language model @chen-2024-reinvoke.

#figure(
  {
    import "assets/reinvoke-plot.typ": diagram
    diagram(width: 90%, height: 3.5cm)
  },
  caption: [
    nDCG\@5 on ToolBench I1–I3 and ToolE single- and multi-tool retrieval. The dense baseline uses Vertex AI text embeddings; Re-Invoke uses the same embedding retriever with text-bison for query generation and intent extraction. E-S and E-M denote ToolE single-tool and multi-tool. Values are from Table 1 of @chen-2024-reinvoke.
  ],
  placement: auto,
  scope: "parent",
)<reinvoke-results>

Against the dense Vertex AI baseline, the text-bison Re-Invoke variant improves nDCG\@5 on all five datasets, though the size of the gain varies. On ToolBench I1, nDCG\@5 rises from 0.5962 to 0.611; on I2, from 0.3880 to 0.5379; and on I3, from 0.4633 to 0.5955. On ToolE, the score increases from 0.6522 to 0.7821 for single-tool retrieval, and from 0.5296 to 0.7231 for multi-tool retrieval.

These gains are not uniform. On ToolBench I1, the dense baseline is already 0.5962, and Re-Invoke raises it to 0.6110, a gain of 0.0148. On I2 and I3, the gains are larger: 0.1499 and 0.1322 respectively. ToolE's multi-tool score rises by 0.1935, from 0.5296 to 0.7231. The pattern suggests Re-Invoke is most useful where matching is harder, especially when a request involves multiple tools; it is less compelling where the baseline already performs well. These are benchmark results, however, and do not establish that the same gains will hold for a different catalog, embedding model, or request distribution.

The ablation suggests that the two components help in different situations. On ToolE, synthetic-query expansion accounts for most of the improvement, while on ToolBench I2 and I3, intent extraction contributes more. Combining both generally improves results, though not on every dataset. This fits the authors' explanation that adding user-like language helps match terse tool descriptions, while splitting a complex request helps retrieve tools for separate intents @chen-2024-reinvoke.

The paper also tests whether improved retrieval helps complete tasks. When paired with ToolLLaMA, Re-Invoke achieves an average pass rate of 56.07% across six ToolBench subsets, compared with 52.13% without a retriever and 52.63% using ToolLLM's retriever. The average pass rate is 3.44 percentage points higher than with ToolLLM's retriever and 3.94 points higher than without a retriever. Pass rate measures whether the full agent-and-tool pipeline completes an instruction, not retrieval quality alone @chen-2024-reinvoke @qin2024-toolllm.

The retrieval and pass-rate results answer different questions. nDCG\@5 measures the ordering of judged-relevant tools near the top of a list; it does not measure whether the selected tool's API call is valid or whether a multi-step task succeeds. Pass rate measures a task completion, but it also depends on ToolLLaMA, the execution environment, and the agent's ability to recover from mistakes. The paper therefore provides evidence that Re-Invoke improves retrieval on these datasets, plus a result in one end-to-end setup, not a general guarantee of better deployed agent performance.

= Costs and limits

Re-Invoke avoids training a retriever on labeled query-tool pairs, but it is not computation-free. During indexing, an LLM generates ten synthetic queries for every tool document, and the system creates and embeds an augmented copy for each query. This work happens offline, but it grows with the catalog and a deployment would need to regenerate and re-embed affected documents when they change. At query time, another LLM call extracts the request's tool-related intents before retrieval. The authors test different LLMs for these steps, but do not report a complete per-query latency or serving-cost comparison. Therefore, the retrieval gains alone do not show whether Re-Invoke is worthwhile for a system with strict response-time or API-cost limits @chen-2024-reinvoke.

The method also depends on the quality of its generated representations. Synthetic queries may fail to capture how a tool is actually used, especially when its documentation omits API or parameter details. Intent extraction may likewise miss or distort a request's needs. The authors' case studies show that Re-Invoke can select the wrong tool when candidates are very similar, for example, confusing house-purchasing and house-renting tools. The paper suggests more explicit synthetic queries as one possible way to address this problem, but the examples show that the method does not eliminate retrieval errors @chen-2024-reinvoke.

Finally, retrieval scores do not guarantee successful tool use. Re-Invoke's end-to-end evaluation pairs its retriever with ToolLLaMA and an agent that can try alternative paths; the resulting pass rate reflects that combined system, not the retriever alone. The retrieval experiments use ToolBench and ToolE, so their results establish performance on those benchmarks rather than latency, reliability, or accuracy in every deployed tool catalog. AnyTool illustrates a more involved alternative: its hierarchical search and self-reflection can recover from failed choices, but the authors report substantial resource use, with an average of 43.3 OpenAI API calls and 136,000 tokens per query in their evaluation. Since AnyTool and Re-Invoke use different systems and evaluations, these figures are a warning about the potential cost of agent-driven search, not a direct cost comparison @chen-2024-reinvoke @du2024-anytool @qin2024-toolllm.

These systems place the cost of tool use in different parts of the pipeline. Re-Invoke spends effort on offline query generation and a query-time intent-extraction call, then uses retrieval to produce candidates. AnyTool uses hierarchical retrieval inside an agent loop and may call the model repeatedly when it reflects or retries. ToolLLM instead builds training data and trains a model for tool use over its API collection. Their reported scores are not directly comparable; they use different tasks, systems, and evaluation protocols. The practical choice depends on whether a deployment can pay for preprocessing, has labeled training data, or needs recovery through iterated search.

= When to reach for it

Re-Invoke is a good fit when an agent must search a large tool catalog, labeled query-tool training pairs are unavailable, and requests often combine multiple tool-related intents. It is most attractive when the catalog can be processed offline, is updated infrequently enough that synthetic-query generation and re-embedding can be handled offline, and when the added LLM call for extraction is acceptable. Its benchmark results suggest that document expansion and intent-aware ranking can improve retrieval, particularly on ToolE's multi-tool queries @chen-2024-reinvoke.

For a smaller catalog, or one with clear tool descriptions and simple requests, a conventional dense retriever may be preferable: it avoids generating synthetic queries and extracting intents, reducing system complexity and likely query-time processing. If labeled query-tool pairs are available and the goal is a trained retriever, ToolLLM offers a different approach. If the system needs an LLM to explore a hierarchy of tools and retry after failures, and can tolerate more calls and cost, AnyTool is an alternative. Gorilla addresses another problem: grounding API-call generation in documentation after a suitable API has been identified, rather than retrieving candidates from a large catalog @qin2024-toolllm @du2024-anytool @patil2024-gorilla.

In short, reach for Re-Invoke when broad zero-shot retrieval and multi-intent requests matter more than minimizing preprocessing and inference overhead. It improves one important step in tool use, but it is not a substitute for a downstream system that validates calls and handles execution failures.

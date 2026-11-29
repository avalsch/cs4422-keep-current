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

= The Problem

An LLM agent can only use an API if it first identifies a tool that can help with the user's request.

As the tool catalog grows, selecting relevant tools becomes difficult. Providing a comprehensive list of tool descriptions in the prompt may exceed an LLM's context limit. Even when the descriptions fit, models may struggle to use relevant information in long contexts. Requests can also contain background details that obscure one or more underlying tool-use intents. Re-Invoke identifies these as challenges to retrieving tools from large toolsets @chen-2024-reinvoke. AnyTool and ToolLLM demonstrate the scale of the setting, working with catalogs containing more than 16,000 APIs @qin2024-toolllm @du2024-anytool.

Tool retrieval is distinct from generating a valid API call or completing a multi-step task. A system may retrieve a relevant tool call but still use the wrong parameters, or fail when a sequence of calls is required. The papers reviewed here address different parts of this broader problem. Gorilla @patil2024-gorilla grounds API-call generation in documentation, while AnyTool @du2024-anytool and ToolLLM @qin2024-toolllm consider tool use across large catalogs and complex tasks. Re-Invoke @chen-2024-reinvoke focuses on retrieving candidate tools, including for requests with multiple intents, without labeled query-tool training pairs.

This paper examines how Re-Invoke changes tool and query representations to improve retrieval, what evidence supports the approach, and when its additional processing is worth the cost.

= How it Works

Re-Invoke treats tool selection as a retrieval problem, retrieving the most relevant tools for a user request from a corpus of tool documents. It improves this retrieval in two ways: it augments tool documents with synthetic user queries and extracts tool-related intents from the user's request. Retrieval can use either sparse BM25 retreival or dense embedding similarity; the authors evaluate both.

== Offline document expansion

During indexing, an LLM generates ten synthetic queries for each tool document. Each query is appended to the original document to create a separate augmented copy, producing an expanded representation that is embedded and indexed. The copies provide examples of how a user might describe the tool's function, rather than relying only on the wording of its documentation. At retrieval time, Re-Invoke averages the embeddings of a tool's augmented copies to represent that tool.

== Query-time intent extraction

At query time, a language model extracts the underlying tool-related intent or intents from the user's request, filtering out irrelevant background context. Each extracted intent is embedded in the same space as the tool representation. For example, @reinvoke-fig-2 illustrates separating "book a flight to New York City" from "rent a sedan in New York City" in a request that also mentions travel context.

#figure(
  image("assets/reinvoke-fig-2.png"),
  caption: [
    An overview of Re-Invoke for tool retrieval tasks. (*Top*) A query generator generates diverse synthetic queries from the tool documents and each synthetic query is concatenated with the tool document to create multiple copies of the expanded tool document. (*Bottom*) An intent extractor synthesizes multiple underlying intents from the user queries in order to retrieve the relevant tools. From @chen-2024-reinvoke[p. 4707]
  ],
  scope: "parent",
  placement: auto,
)<reinvoke-fig-2>

== Ranking and selection

For each intent, Re-Invoke computes a similarity score between the intent embedding and every tool representation, then ranks the tools for that intent. It represents each tool's position in that ranking as a tuple, first the tool's rank, then its similarity score. For each tool, the system takes its best tuple across all extracted intents, then returns the top $k$ tools by that ordering. This lets a tool rank highly if it is strongly relevant to any one intent, rather than requiring it to match the whole request.

 The downstream agent can then use the retrieved candidates in its tool-calling process.

Together, document expansion and intent extraction address two different mismatches: tool documentation may not resemble user language, and a complex request may combine distinct tool needs or bury them in context. The method depends on the generated queries and extracted intents producing useful representation. The authors report that similar tools can still be confused, and that missing API or parameter details can make intended tool usage difficult to infer @chen-2024-reinvoke.

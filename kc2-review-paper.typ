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

As the tool catalog grows, selecting relevant tools becomes difficult. Providing a comprehensive list of tool descriptions in the prompt can exceed an LLM's context limit, and models may struggle to use relevant information in long contexts. A further challenge is that requests can contain background details that obscure one or more underlying tool-use intents. Re-Invoke identifies these as obstacles to retrieval from large toolsets @chen-2024-reinvoke. AnyTool and ToolLLM demonstrate the scale of the setting, working with catalogs containing more than 16,000 APIs @qin2024-toolllm @du2024-anytool.

Tool retrieval is also distinct from generating a valid API call or completing a multi-step task. A system may find a relevant tool call but still choose the wrong parameters, or fail when a sequence of calls is required. The papers reviewed here address different parts of this broader problem. Gorilla @patil2024-gorilla grounds API-call generation in documentation, while AnyTool @du2024-anytool and ToolLLM @qin2024-toolllm consider tool use across larger catalogs and more complex tasks. Re-Invoke @chen-2024-reinvoke focuses on retrieving candidate tools, including for requests with multiple intents,without labeled query-tool training pairs.

This paper examines how Re-Invoke changes tool and query representations to improve retreival , what evidence supports the approach, and when its additional processing is worth the cost.


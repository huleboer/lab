"""A small crew: a researcher lists facts, a writer turns them into a short note."""
import os
import sys

os.environ.setdefault("CREWAI_DISABLE_TELEMETRY", "true")
os.environ.setdefault("CREWAI_TRACING_ENABLED", "false")

from crewai import LLM, Agent, Crew, Process, Task

llm = LLM(
    model=os.environ.get("MODEL", "ollama/qwen3.5:2b"),
    base_url=os.environ.get("OLLAMA_URL", "http://localhost:11434"),
    temperature=0.2,
    context_window_size=int(os.environ.get("CONTEXT", "32768")),
    reasoning_effort="none",         # don't "think" first: on a CPU that takes minutes
    timeout=1800,
)

researcher = Agent(
    role="Systems researcher",
    goal="List correct, concrete facts about {topic}",
    backstory="You have run servers for twenty years and dislike vague claims.",
    llm=llm,
    max_iter=3,
)
writer = Agent(
    role="Technical writer",
    goal="Write short notes that a busy administrator can act on",
    backstory="You cut every sentence that doesn't help the reader.",
    llm=llm,
    max_iter=3,
)

facts = Task(
    description="List the five most important facts about {topic}, one line each.",
    expected_output="Five numbered lines.",
    agent=researcher,
)
note = Task(
    description="Turn the facts into a note of at most 120 words, ending with one action to take.",
    expected_output="A short Markdown note with a title.",
    agent=writer,
    context=[facts],                 # only this task's output is handed over, not the whole chat
    output_file="out/note.md",
)

if __name__ == "__main__":
    topic = " ".join(sys.argv[1:]) or "why backups need restore tests"
    crew = Crew(agents=[researcher, writer], tasks=[facts, note], process=Process.sequential)
    result = crew.kickoff(inputs={"topic": topic})
    print(result.raw)
    print(result.token_usage, file=sys.stderr)

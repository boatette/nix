import asyncio
import os
import signal
import time
from pathlib import Path
from typing import Annotated, Literal

from mcp.server.mcpserver import Context, MCPServer
from pydantic import Field

PI = os.environ["DELEGATE_PI"]
PROVIDER = os.environ["DELEGATE_PROVIDER"]
MODEL = os.environ["DELEGATE_MODEL"]

TIMEOUT = 20 * 60
MAX_OUTPUT = 12000

READ_TOOLS = "read,grep,find,ls"
EDIT_TOOLS = READ_TOOLS + ",bash,edit,write"

RULES = """You are a worker for a larger model, which pays for every word you send back.
Do only the task you are given, then stop.
Reply with the result alone: findings as path:line with the line's gist, no preamble, no recap of the task.
If you can't finish or aren't sure, say so plainly in one line rather than guessing.
When you change files, end with the list of files you changed."""

server = MCPServer(
    "local-models",
    instructions=(
        f"Hands work to {MODEL}, a local model on this PC. It is free but slow (about 15 tokens a second) "
        "and weaker than you: give it reading, searching, summarising and mechanical edits, keep the judgement."
    ),
)

# the router holds one model on the 4 GB card, so jobs queue rather than swap it
lock = asyncio.Lock()


def clip(text: str) -> str:
    text = text.strip()
    if len(text) <= MAX_OUTPUT:
        return text
    return text[:MAX_OUTPUT] + f"\n[cut at {MAX_OUTPUT} of {len(text)} characters]"


async def run(args: list[str], cwd: str, ctx: Context) -> str:
    async with lock:
        proc = await asyncio.create_subprocess_exec(
            PI,
            "--print",
            "--no-session",
            "--provider",
            PROVIDER,
            "--model",
            MODEL,
            *args,
            cwd=cwd,
            # stdin is the mcp channel
            stdin=asyncio.subprocess.DEVNULL,
            stdout=asyncio.subprocess.PIPE,
            stderr=asyncio.subprocess.PIPE,
            start_new_session=True,
        )
        started = time.monotonic()
        job = asyncio.ensure_future(proc.communicate())
        while not job.done():
            elapsed = time.monotonic() - started
            if elapsed > TIMEOUT:
                os.killpg(proc.pid, signal.SIGKILL)
                await job
                return f"error: the local model gave no answer within {TIMEOUT // 60} minutes"
            # keeps clients that reset their timeout on progress waiting
            await ctx.report_progress(
                elapsed, message=f"{MODEL} working, {int(elapsed)} s"
            )
            await asyncio.wait({job}, timeout=20)
        out, err = job.result()

    if proc.returncode != 0:
        tail = err.decode(errors="replace").strip()[-2000:]
        return f"error: pi exited with {proc.returncode}\n{tail}"
    return clip(out.decode(errors="replace"))


def directory(cwd: str) -> str:
    path = Path(cwd).expanduser()
    if not path.is_absolute() or not path.is_dir():
        raise ValueError(f"cwd must be an absolute path to a directory: {cwd}")
    return str(path)


async def changes(cwd: str) -> str:
    proc = await asyncio.create_subprocess_exec(
        "git",
        "-C",
        cwd,
        "status",
        "--short",
        stdin=asyncio.subprocess.DEVNULL,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.DEVNULL,
    )
    out, _ = await proc.communicate()
    if proc.returncode != 0:
        return ""
    status = out.decode(errors="replace").strip() or "clean"
    return f"\n\ngit status --short:\n{status}"


@server.tool()
async def delegate(
    task: Annotated[
        str,
        Field(
            description="A self-contained task: the worker hasn't seen this conversation. "
            "Name absolute paths and say what form the answer should take."
        ),
    ],
    cwd: Annotated[
        str, Field(description="Absolute path of the directory the worker starts in")
    ],
    ctx: Context,
    mode: Annotated[
        Literal["read", "edit"],
        Field(
            description="read: read, grep, find, ls, web search and nixpkgs lookups. "
            "edit: also bash, edit and write; check the changes it reports before trusting them."
        ),
    ] = "read",
    thinking: Annotated[
        Literal["off", "low", "high"] | None,
        Field(
            description="How long it thinks first. off for lookups, high for anything that needs care."
        ),
    ] = None,
) -> str:
    """Give a task to a local agent on this PC, which reads and searches files (and in edit mode changes them)
    itself and returns only its answer. Use it for sweeps over many files, summarising long files or logs,
    web and nixpkgs lookups and mechanical edits, so their contents never enter your context. One job runs at
    a time and can take minutes."""
    cwd = directory(cwd)
    args = [
        "--tools",
        EDIT_TOOLS if mode == "edit" else READ_TOOLS,
        "--append-system-prompt",
        RULES,
    ]
    if thinking:
        args += ["--thinking", thinking]
    answer = await run([*args, task], cwd, ctx)
    if mode == "edit":
        answer += await changes(cwd)
    return answer


@server.tool()
async def local_ask(
    prompt: Annotated[str, Field(description="The question or instruction")],
    ctx: Context,
    files: Annotated[
        list[str],
        Field(
            description="Absolute paths of text files the local model reads before answering"
        ),
    ] = [],
) -> str:
    """Ask the local model one question with no tools, about files it reads itself: summarise, explain, extract
    or draft from them without their contents entering your context. Faster than delegate."""
    for f in files:
        if not Path(f).is_absolute() or not Path(f).is_file():
            raise ValueError(f"not an absolute path to a file: {f}")
    args = ["--no-tools", "--thinking", "off", "--append-system-prompt", RULES]
    return await run([*args, *(f"@{f}" for f in files), prompt], "/", ctx)


if __name__ == "__main__":
    server.run()

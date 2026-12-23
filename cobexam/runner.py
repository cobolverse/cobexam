"""Compile and run programs in a scratch directory, with limits."""
import hashlib
import json
import os
import re
import shutil
import subprocess
import tempfile
import threading
from pathlib import Path

RUN_SECONDS = 10
OUTPUT_BYTES = 1 << 20
MEMORY_BYTES = 1 << 30


try:
    import resource
except ImportError:  # Windows can put the questions to a model, but can't grade
    resource = None


class BuildError(Exception):
    """The program does not compile. The message is the compiler's."""


def _limits():
    resource.setrlimit(resource.RLIMIT_CPU, (RUN_SECONDS, RUN_SECONDS))
    resource.setrlimit(resource.RLIMIT_FSIZE, (OUTPUT_BYTES, OUTPUT_BYTES))
    resource.setrlimit(resource.RLIMIT_AS, (MEMORY_BYTES, MEMORY_BYTES))
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))


def _environment(home):
    return {"PATH": "/usr/local/bin:/usr/bin:/bin", "HOME": str(home), "TMPDIR": str(home),
            "LC_ALL": "C.UTF-8", # cobc's C for a contained CALL needs the older rules for pointer types.
            "COB_CFLAGS": "-O0 -pipe -std=gnu17 -Wno-incompatible-pointer-types"}


def normalize(text):
    """What counts as the same output: trailing spaces and final blank lines don't."""
    return "\n".join(line.rstrip() for line in text.splitlines()).rstrip("\n")


class Program:
    """A compiled program (or a Python script). run() feeds it stdin."""

    def __init__(self, argv):
        self.argv = argv

    def run(self, text):
        """(status, stdout): status is "ok", "timeout" or "exit N"."""
        with tempfile.TemporaryDirectory(prefix="cobexam-run-") as cwd:
            out = Path(cwd) / ".stdout"
            work = Path(cwd) / "work"
            work.mkdir()
            with out.open("wb") as stdout:
                try:
                    done = subprocess.run(
                        self.argv, input=text.encode("latin-1", "replace"), stdout=stdout,
                        stderr=subprocess.DEVNULL, cwd=work, env=_environment(work),
                        timeout=RUN_SECONDS, preexec_fn=_limits, start_new_session=True)
                    status = "ok" if done.returncode == 0 else "exit %d" % done.returncode
                except subprocess.TimeoutExpired:
                    status = "timeout"
            return status, out.read_bytes().decode("latin-1")


class Builder:
    """Builds sources once each, into one scratch directory."""

    def __init__(self):
        self.root = Path(tempfile.mkdtemp(prefix="cobexam-build-"))
        self._cache, self._locks, self._lock = {}, {}, threading.Lock()

    def close(self):
        shutil.rmtree(self.root, ignore_errors=True)

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.close()

    def build(self, language, source):
        key = hashlib.sha256((language + "\0" + source).encode()).hexdigest()[:24]
        with self._lock:
            lock = self._locks.setdefault(key, threading.Lock())
        with lock:
            if key not in self._cache:
                try:
                    self._cache[key] = getattr(self, "_" + language)(source, self.root / key)
                except BuildError as error:
                    self._cache[key] = error
        result = self._cache[key]
        if isinstance(result, BuildError):
            raise result
        return result

    @staticmethod
    def _compile(argv, cwd):
        try:
            done = subprocess.run(argv, cwd=cwd, env=_environment(cwd), capture_output=True,
                                  timeout=120)
        except subprocess.TimeoutExpired:
            raise BuildError("the compiler took over two minutes") from None
        if done.returncode:
            message = done.stderr.decode("utf-8", "replace").replace(str(cwd) + "/", "")
            raise BuildError(message.strip()[:2000] or "the compiler failed")

    def _cobol(self, source, home):
        home.mkdir()
        (home / "program.cbl").write_text(source.rstrip("\n") + "\n")
        fixed = ["cobc", "-x", "-o", "program", "program.cbl"]
        try:
            self._compile(fixed, home)
        except BuildError as error:
            # Free-format answers are fine too, but report fixed-format errors.
            try:
                self._compile(fixed[:1] + ["-free"] + fixed[1:], home)
            except BuildError:
                raise error from None
        return Program([str(home / "program")])

    def _system(self, source, home):
        """Several programs and copybooks, packed by honours.pack."""
        system = json.loads(source)
        home.mkdir()
        for name, text in system["files"].items():
            (home / name).write_text(text.rstrip("\n") + "\n")
        others = [n for n in system["files"] if n.endswith(".cbl") and n != system["main"]]
        self._compile(["cobc", "-x", "-o", "program", system["main"]] + others, home)
        return Program([str(home / "program")])

    def _rust(self, source, home):
        home.mkdir()
        (home / "program.rs").write_text(source)
        self._compile(["rustc", "--edition", "2021", "-O", "-o", "program", "program.rs"], home)
        return Program([str(home / "program")])

    def _python(self, source, home):
        home.mkdir()
        script = home / "program.py"
        script.write_text(source)
        try:
            compile(source, "program.py", "exec")
        except (SyntaxError, ValueError) as error:
            raise BuildError(str(error)) from None
        return Program(["python3", "-I", str(script)])


FENCE = re.compile(r"^[ \t]*(`{3,}|~{3,})[^\n]*\n(.*?)(?:^[ \t]*\1[ \t]*$|\Z)", re.M | re.S)


def extract(answer):
    """The last fenced code block with anything in it, or the whole answer."""
    blocks = [m.group(2) for m in FENCE.finditer(answer.replace("\r\n", "\n"))]
    blocks = [b for b in blocks if b.strip()]
    return blocks[-1] if blocks else answer.replace("\r\n", "\n")


def extract_files(answer, names):
    """{name: text} of the fenced blocks labelled with one of the names.

    The label is the line before the fence, the fence line, or a FILE: line at
    the top of the block. A program without one is known by its PROGRAM-ID.
    """
    answer, files, end = answer.replace("\r\n", "\n"), {}, 0
    for found in FENCE.finditer(answer):
        text = found.group(2)
        before = answer[end:found.start()].strip().splitlines()[-1:]
        label = " ".join(before + found.group(0).splitlines()[:1])
        end = found.end()
        inside = re.match(r"[ \t*>]*FILE:[^\n]*\n", text, re.I)
        if inside:
            label, text = inside.group(0), text[inside.end():]
        words = re.findall(r"[A-Z0-9-]+\.[A-Z]+", label.upper())
        hits = [n for n in names if n.upper() in words]
        if not hits:
            program = re.search(r"PROGRAM-ID\.\s+([A-Z0-9-]+)", text.upper())
            hits = [n for n in names if program and n.upper() == program.group(1) + ".CBL"]
        if len(hits) == 1 and text.strip():
            files[hits[0]] = text
    return files

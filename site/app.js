"use strict";
const $ = (id) => document.getElementById(id);
const make = (tag, props = {}, ...kids) => {
  const node = Object.assign(document.createElement(tag), props);
  node.append(...kids);
  return node;
};
const tidy = (text) => text.replace(/\r/g, "").split("\n").map((l) => l.trimEnd()).join("\n").replace(/\n+$/, "");

let data, form = "bug";

function listing(question, onPick) {
  const box = $("listing");
  box.replaceChildren(...question.code.trimEnd().split("\n").map((text, i) => {
    const line = make(onPick ? "button" : "div", { className: "line" }, make("i", {}, String(i + 1)), text.slice(6) || " ");
    if (onPick) {
      line.type = "button";
      line.addEventListener("click", () => onPick(i + 1, line));
    }
    return line;
  }));
  box.scrollTop = 0;
}

function reveal(question) {
  const lines = $("listing").children;
  question.lines.forEach((n) => lines[n - 1] && lines[n - 1].classList.add("hit"));
  const first = lines[question.lines[0] - 1], box = $("listing");
  if (first) box.scrollTop = first.offsetTop - box.offsetTop - box.clientHeight / 3;
}

function bug(question) {
  let tries = 0, over = false;
  const verdict = make("div", { className: "marked" });
  const finish = (words) => {
    over = true;
    reveal(question);
    verdict.replaceChildren(make("p", { className: "mark tight" }, words),
      make("p", { className: "tight" }, "The repair:"), make("pre", {}, question.patch || "(a line was missing)"));
    act.remove();
  };
  const give = make("button", { type: "button", className: "quiet" }, "Show me");
  give.addEventListener("click", () => finish("See me after class"));
  const act = make("div", { className: "act" }, give);
  $("sheet").replaceChildren(make("p", {}, "The complaint: " + question.ticket),
    make("p", {}, "Click the line where it goes wrong. If something is missing, click next to the gap."), verdict, act);
  listing(question, (n, line) => {
    if (over) return;
    tries += 1;
    if (question.lines.includes(n)) {
      finish(tries === 1 ? "✓ First try!" : "✓ Got it in " + tries);
    } else {
      line.classList.add("miss");
      verdict.replaceChildren(make("p", { className: "mark" }, "✗ Not line " + n));
    }
  });
}

function predict(question) {
  const answer = make("textarea", { spellcheck: false, autocapitalize: "off" });
  answer.setAttribute("aria-label", "The program's output");
  const verdict = make("div", { className: "marked" });
  const right = question.answer.split("\n");
  const show = (mine) => {
    const good = right.filter((l, i) => mine[i] === l).length;
    const whole = good === right.length && mine.length === right.length;
    const pre = make("pre");
    for (let i = 0; i < Math.max(right.length, mine.length); i++) {
      if (mine[i] === right[i]) pre.append("✓ " + right[i] + "\n");
      else pre.append(make("span", { className: "bad" }, "✗ ", make("s", {}, mine[i] || "(nothing)"), "\n"));
    }
    verdict.replaceChildren(make("p", { className: "mark tight" }, whole ? "✓ Full marks" : good + " of " + right.length + " lines"), pre);
  };
  const markIt = make("button", { type: "button" }, "Mark it");
  markIt.addEventListener("click", () => show(tidy(answer.value).split("\n")));
  const give = make("button", { type: "button", className: "quiet" }, "Show the answer");
  give.addEventListener("click", () => verdict.replaceChildren(make("p", { className: "tight" }, "It prints:"), make("pre", {}, question.answer)));
  $("sheet").replaceChildren(make("p", { className: "tight" }, "The input:"), make("pre", {}, question.input),
    make("p", { className: "tight" }, "The output (spaces count, except at the end of a line):"), answer,
    make("div", { className: "act" }, markIt, give), verdict);
  listing(question);
}

function open(question) {
  (question.form === "bug" ? bug : predict)(question);
}

function choose(next) {
  form = next;
  document.querySelectorAll(".tabs button").forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.form === form)));
  const mine = data.questions.filter((q) => q.form === form);
  if (form === "bug") mine.sort((a, b) => ["easy", "medium", "hard"].indexOf(a.level) - ["easy", "medium", "hard"].indexOf(b.level));
  $("which").replaceChildren(...mine.map((q) => make("option", { value: q.id }, q.title + (q.level ? " (" + q.level + ")" : ""))));
  open(mine[0]);
}

function markSheet(paper, rows, lead) {
  const cell = (kind) => (kind ? kind.passed + "/" + kind.total : "");
  const row = (r) => make("tr", {},
    make("td", {}, r.model, make("small", {}, r.note || [r.settings, "seed " + r.seed, r.date].filter(Boolean).join(", "))),
    make("td", {}, cell(r.kinds.fix)), make("td", {}, cell(r.kinds.translate)), make("td", {}, cell(r.kinds.explain)),
    make("td", { className: "score" }, r.score.toFixed(1)));
  $(rows).replaceChildren(...paper.rows.map(row), ...paper.checks.map(row));
  $(lead).textContent = paper.rows.length
    ? "Every score here comes from a real run whose answers are in the repository. The last two rows check the grader itself."
    : "No model has sat this paper yet. These two rows check the grader itself: known good answers must get 100 and lazy ones must get 0.";
}

fetch("data.json").then((r) => r.json()).then((d) => {
  data = d;
  $("f-exam").textContent = d.exam;
  $("f-total").textContent = d.total;
  $("f-tests").textContent = d.tests;
  $("f-bank").textContent = "Question bank " + d.bank + ".";
  for (const k of ["fix", "translate", "explain"]) $("n-" + k).textContent = d.kinds[k] + " questions";
  $("programs").replaceChildren(...d.programs.map((p) => make("li", {}, make("strong", {}, p.title), " (" + p.lines + " lines)", make("small", {}, p.features.join(", ")))));
  markSheet(d, "rows", "marks-lead");
  markSheet(d.honours, "h-rows", "h-lead");
  $("h-total").textContent = d.honours.total;
  for (const k of ["fix", "translate", "explain"]) $("h-" + k).textContent = d.honours.kinds[k] + " questions";
  $("systems").replaceChildren(...d.honours.systems.map((s) => make("li", {}, make("strong", {}, s.title), " (" + s.files + " files, " + s.lines + " lines)", make("small", {}, s.features.join(", ")))));
  choose("bug");
  document.querySelectorAll(".tabs button").forEach((b) => b.addEventListener("click", () => choose(b.dataset.form)));
  $("which").addEventListener("change", (e) => open(data.questions.find((q) => q.id === e.target.value)));
});

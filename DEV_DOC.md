# Developer documentation

The technical details of Judas. To install and use him, see the [README](README.md).

## Running

`hsy run` builds for speed (`release = true` in `hesychia.toml`); a debug build, `hsy run --debug`, is much slower with a model. Words after `--` go to Judas: `hsy run -- --port 5000`, or `--no-browser`. `hsy build` gives the program in `target/release/`.

| Variable | Use |
| --- | --- |
| `JUDAS_HOME` | Where Judas keeps everything, `~/.judas` by default |
| `JUDAS_LISTEN` | The address he listens on, `127.0.0.1` by default |
| `JUDAS_AI` | The address of a program that holds the model, such as `http://ai:4949`, instead of a model loaded by Judas; it speaks as the one of [Cephas](https://github.com/Data-AI-tools/Cephas) does |

The page loads nothing from the internet and refuses requests from other sites.

## What is saved

In `~/.judas`: `book.json`, the projects with their evidence, and the evidence that waits for a project; `options.json`, the model and the night mode; `model/`, what the model has read of its instructions, so that it reads them only once. None of it is encrypted. The files you import are not kept, only what was found in them.

## From a message to a verdict

1. Dangers come first, seen by the code without any model (`watching.hsy`). Plain orders are read by the code too (`orders.hsy`). The model sorts the rest (`requests.txt`).
2. A new project: the model says whether it would hurt somebody (`harms.txt`), then fills in the card (`cards.txt`): goal, deadline, means, done. It sorts each part, clear or vague (`clarity.txt`). The code asks for what is missing, and challenges a vague part once (`asking.hsy`, `parts.hsy`).
3. The page goes on by itself (`then` in an answer): what the project rests on (`claims.txt`), the facts weighed one by one against each of these claims (is it about it, `subjects.txt`, then what does it say, `proofs.txt`), the verdict, the next step (`steps.txt`, `chances.txt`).
4. News is sorted (`kinds.txt`): it changes a line of the card (`updates.txt`) or becomes a fact (`facts.txt`), which is weighed. Then the verdict comes again, with what changed since the last one.

**The verdict is decided by the code** (`src/planning/judging.hsy`), from where each claim stands. The model only says whether the goal fits the time and the means (`fits.txt`), and writes why (`verdicts.txt`). A date that is over is seen by the code (`past.hsy`).

**What proves:** data, a figure the person gives, or something done. An opinion without a figure, a principle, a record or a chain is only given to the model as context. The five facts closest to a claim, by the roots of the words, are weighed at each turn.

**What the model writes is never trusted.** A figure that nobody gave is refused (`counting.hsy`): the answer is written again, then replaced by fixed words. Only a step can hold a number of its own, two digits at most, such as “ask 20 people”. What comes from Judas's own examples is refused as well (`is_borrowed`, `is_copied`).

## What is found in a table

`src/measuring/` does every calculation; the model does none.

| Finding | Condition |
| --- | --- |
| Goes up or down over time | 4 periods or more, a correlation with time of 0.7 or more, a change of 10% or more |
| Stays flat | the same, under 0.4 and under 10% |
| Two columns move together | 10 rows or more, a correlation of 0.4 to 0.98 (above, both say the same thing) that is over 3 standard errors |
| Highest for one answer | 5 rows or more on each side, a gap over 3 standard errors |
| Shares and averages | 10 rows or more |

Periods are months, or weeks when the table lasts less than 100 days. When rows are counted, a month or a week cut short at either end is left out. At most 10 findings are kept, in this order. Tables are read one by one: to compare columns of two tables, join them first, in Joseph for example.

Judas says that two things move together, never that one causes the other.

## Folders

| Folder | Holds |
| --- | --- |
| `src/planning/` | The projects, their claims and evidence, and the rules of the verdict |
| `src/measuring/` | What a table shows |
| `src/thinking/` | The model, its instructions, and what messages mean |
| `src/answering/` | What Judas answers to each request |
| `src/exporting/` | His JSON file, and the files of the other tools |
| `src/storing/` | What is saved |
| `src/serving/` | The page and its local server, shared in spirit with the other tools |

Changing a `.txt` file of `src/thinking/` makes the model read it again at the next start.

## Check

```sh
hsy test                       # the tests of the code
tests/page.sh asan             # the page, mistakes included, with a tiny model that writes nonsense
tests/conversation.sh asan     # a whole project, with a false model that answers well
```

Both sessions refuse any leak and need python3. `valgrind` instead of `asan` also works; it is slower.

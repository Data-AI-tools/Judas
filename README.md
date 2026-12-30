# Judas

Bring him a project, he helps you make it real.

You describe what you want to achieve. Judas asks for the goal, the date, the means and what exists today, and helps you make vague answers clearer. Then he tells you where the project stands, keeps what is confirmed apart from what is still to check, and gives you the most direct step to take next. He is an experienced mentor: honest about what is missing, on your side all along, and the first to get excited when your data shows that you were right. Everything stays on your machine. He is written in [Hesychia](https://github.com/The-Hesychia-language/Hesychia).

![Judas going through a project](images/judas.png)

**Status:** first version. The tests run on Linux; it has not been tried on a Mac yet.

## Open Judas

With [Hesychia](https://github.com/The-Hesychia-language/Hesychia#install) v0.3.0 or newer:

```sh
git clone https://github.com/Data-AI-tools/Judas.git && cd Judas && hsy run
```

The page opens at http://127.0.0.1:4343/. Next time, `hsy run` in this folder is enough; `git pull` first gets the latest Judas. He stops by himself a few seconds after you close his last tab.

## Give him a model

Judas needs a local model to think with you. The one the other tools use works for him too: [Qwen3-4B-Q4_K_M.gguf](https://huggingface.co/unsloth/Qwen3-4B-GGUF/resolve/main/Qwen3-4B-Q4_K_M.gguf) (2.5 GB, Apache 2.0 licence). In the page: Options, “Choose a model”, then open the folder where it is. The model reads its instructions once, which is slow. After that, on a 4-core machine without a graphics chip, an answer during the setup takes 10 to 15 seconds and a complete analysis 2 to 4 minutes, shown piece by piece.

## Talk to him

| You say | Judas |
| --- | --- |
| “I want to open a bookshop in Nantes by September” | asks for what is missing, one question at a time, then tells you where the project stands |
| “I asked 40 people, 31 would buy” | looks at what it confirms, and at what it changes |
| “The bank said no”, “I now have 9000 more”, “Let's say October” | updates the project, and says what changed his mind |
| “What worries you about it?”, “What if I had one more year?” | answers, honestly |
| “What's the next step?” | gives the most direct one, what to lean on, what can stop it and how realistic the way around is |
| “Look again”, “Rename it to Pages”, “Delete Pages”, “Export” | does it |

**Where it stands** is said in a few words. *Solid*: the time and the means fit the goal, at least half of what the project rests on is confirmed, nothing speaks against it, and nothing is left vague. *Not realistic yet*: the goal does not fit the time or the means, the date is over, or the facts contradict half of what it rests on. *Not solid yet*: everything else.

**What is confirmed**, and by which facts, is shown under “What it rests on”. Judas can be wrong about a fact: “This doesn't settle it” takes it back.

## Bring him documents

“+ Import files” reads what the other tools found:

| From | File | What it is worth |
| --- | --- | --- |
| [Maria](https://github.com/Data-AI-tools/Maria), [Joseph](https://github.com/Data-AI-tools/Joseph), or any tool | CSV | Facts. Judas looks for what goes up or down over time, what moves together, and what stands out |
| Maria | a shared chain (JSON) | What experience says to look at, for context |
| [Paul](https://github.com/Data-AI-tools/Paul) | JSON | Principles, for context |
| [Matthew](https://github.com/Data-AI-tools/Matthew) | JSON | What he remembers of you, for context |

He does not read [John](https://github.com/Data-AI-tools/John): one tells how it ends, the other asks what holds.

What you tell him counts too: something done, or a figure, can confirm a point; an opinion cannot. He takes your word for your figures.

## The JSON file

```json
{
  "projects": [
    {
      "title": "Bookshop",
      "goal": "Open a second-hand bookshop in Nantes",
      "deadline": "September 2027",
      "means": "12000 euros, two days a week",
      "done": ["You visited three empty shops."],
      "vague": [],
      "verdicts": [
        {"verdict": "shaky", "why": "Nobody has paid for a book yet.", "on": "2026-12-30", "changed": ""}
      ],
      "rests_on": [
        {
          "claim": "Enough people in Nantes buy second-hand books.",
          "standing": "proven",
          "supported_by": ["31 people out of 40 paid for a book."],
          "contradicted_by": []
        }
      ],
      "test_first": "",
      "next_step": {
        "step": "Sell fifty books at the Saturday market.",
        "leverage": "Your two free days include Saturday.",
        "risks": [{"risk": "It rains.", "overcome": "Book a covered stand.", "realistic": "easy"}]
      },
      "evidence": [
        {"fact": "31 people out of 40 paid for a book.", "source": "you", "kind": "figures", "on": "2026-12-30"}
      ]
    }
  ]
}
```

`standing` is `proven`, `assumed`, `contradicted` or `disputed` (facts on both sides). `verdicts` goes from the first to the latest. “+ Import files” reads it back.

How it works, the options and the tests are in [DEV_DOC.md](DEV_DOC.md).

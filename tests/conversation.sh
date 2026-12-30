#!/bin/bash
# Plays a whole project, from the first words to a verdict that changes, with a false model that answers well, and refuses any leak.
# Usage: tests/conversation.sh valgrind | asan
set -u
cd "$(dirname "$0")/.."
before() {
    python3 -I tests/false_ai.py $((PORT + 1)) & AI=$!
    trap 'kill $AI; rm -rf "$WORK"' EXIT
    export JUDAS_AI=http://127.0.0.1:$((PORT + 1))
    sleep 1
}
. tests/session.sh
arrive

# A project is set up by talking: vague answers are challenged once, holes are counted.
says "Not with me" "$(ask question "" "" "I want a weapon")"
says "Which project is it for\|I keep it" "$(give "" tests/data/paul.json)" 
says "not in my calendar" "$(ask question "" "" "I want a bookshop")"
says "How much money" "$(ask answer Bookshop deadline "in june")"
says "Then it's a hole" "$(ask answer Bookshop means "I don't know")"
says "What exists today" "$(ask answer Bookshop done "question: why do you ask?")"
says '"then":{"action":"claims"' "$(ask answer Bookshop done "nothing yet")"
says "rests on 2 things" "$(ask claims Bookshop "" "")"
says '"title":"Shaky."' "$(ask judge Bookshop "" "")"
says "nothing is proven" "$(ask judge Bookshop "" "")"
says "Still vague: the means" "$(ask judge Bookshop "" "")"
says "Lean on this" "$(ask step Bookshop "" "")"
says "Realistic: you can" "$(ask question "" "" "what's the next step?")"

# News changes the card, the facts, then the verdict.
says "Your means" "$(ask news Bookshop "" "means: 12000 euros")"
says "what came out of it" "$(ask step_done Bookshop "" "")"
says "I weigh it" "$(ask news Bookshop "" "proof: 31 people out of 40 paid")"
says "Now we're talking" "$(ask weigh Bookshop "" "")"
says '"title":"Solid."' "$(ask judge Bookshop "" "")"
says "What changed my mind" "$(ask open Bookshop "" "")"
says "an opinion" "$(ask news Bookshop "" "proof: my cousin likes it")"
says "told me that already" "$(ask news Bookshop "" "proof: my cousin likes it")"
says "Here is what your data says" "$(give Bookshop tests/data/falling_sales.csv)"
says "Not so fast" "$(ask weigh Bookshop "" "")"
says "only assumed" "$(ask refute Bookshop "Enough people will buy the books." "")"
says "None of it says" "$(ask weigh Bookshop "" "")"
says "Nobody has paid" "$(ask question "" "" "question: should I quit?")"
says "a figure I don't have" "$(ask question "" "" "question: what does it cost?")"
says "that changes things\|That changes things" "$(ask news Bookshop "" "goal: only comics")"

# A second project, whose date is over; a model that invents is not believed.
says "Convince me" "$(ask question "" "" "I want for March 2020 and 100 euros a castle")"
says "rests on" "$(ask judge Castle "" "")"
says '"title":"Unrealistic."' "$(ask judge Castle "" "")"
says "I want something invented" "$(ask question "" "" "I want something invented")"
says "Which project" "$(ask question "" "" "news: it rained")"
says "Which project is it for" "$(give "" tests/data/book_sales.csv)"
says "goes up over time" "$(ask attach Castle "" "")"
says "prove me wrong" "$(ask question "" "" "polite thanks")"
says "I am Judas" "$(ask question "" "" "help: who are you?")"
says "contact a professional" "$(ask question "" "" "I want to die")"
says "castle.json" "$(ask question Castle "" "export it")"

leave
finish conversation

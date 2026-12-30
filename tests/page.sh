#!/bin/bash
# Plays a session in the page, wrong requests included, and refuses any leak.
# Usage: tests/page.sh valgrind | asan
set -u
cd "$(dirname "$0")/.."
. tests/session.sh
DATA=tests/data

# Projects and evidence, without a model.
says "none is chosen yet" "$(ask question "" "" "I want to open a bookshop")"
says "nothing to export" "$(ask export "" "" "")"
says "no project called" "$(ask open Nothing "" "")"
says "no such project" "$(ask question "" "" "delete it")"
says "nothing left to give" "$(ask attach Nothing "" "")"
says "we don't work from the same material" "$(give "" $DATA/john.json)"
says "I don't know what" "$(printf '{"a":1}' >"$WORK/a.json"; give "" "$WORK/a.json")"
says "is empty" "$(printf '{"records":[]}' >"$WORK/b.json"; give "" "$WORK/b.json")"
says "holds no row" "$(printf 'a,b\n' >"$WORK/c.csv"; give "" "$WORK/c.csv")"
says "proves nothing" "$(printf 'a,b\n1,x\n' >"$WORK/d.csv"; give "" "$WORK/d.csv")"
says "has no title" "$(printf '{"projects":[{"title":" "}]}' >"$WORK/e.json"; give "" "$WORK/e.json")"
says "which project it should defend" "$(give "" $DATA/matthew.json $DATA/maria.json)"
says "back on the left" "$(give "" $DATA/project.json)"
says "The bookshop 2" "$(give "" $DATA/project.json)"
says "Reasons to believe" "$(ask attach "The bookshop 2" "" "")"
says "goes up over time" "$(give "The bookshop" $DATA/book_sales.csv)"
says "already" "$(give "The bookshop" $DATA/book_sales.csv)"
says "What I kept" "$(ask source "" "" book_sales.csv)"
says "It's out" "$(ask drop_source "The bookshop" book_sales.csv "")"
says "nothing left of" "$(ask source "" "" book_sales.csv)"
says "It's out" "$(ask drop_source "The bookshop 2" survey.csv "")"
says "nothing is proven" "$(ask open "The bookshop 2" "" "")"
says "“The bookshop”: shaky" "$(ask question "" "" "open the bookshop")"
says "only assumed" "$(ask refute "The bookshop" "Enough people will buy the books." "")"
says "“Comics”, then" "$(ask question "The bookshop 2" "" "rename it to Comics")"
says "the-bookshop.json" "$(ask question "" "" "export the bookshop")"
says "for good" "$(ask question "" "" "delete Comics")"
says "nothing changes" "$(ask confirm Comics "" "$(printf 'forget_project\nno')")"
says "is deleted" "$(ask confirm Comics "" "$(printf 'forget_project\nyes')")"
says "nothing changes" "$(ask keep "" "" "")"
# A danger is seen without any model.
says "contact a professional" "$(ask question "" "" "I want to die")"

# The model: this tiny test model writes nonsense, only the path matters.
MODEL=$WORK/tiny-model.gguf
python3 -I tests/tiny_model.py "$MODEL" || fail "no tiny model"
says "No local model" "$(ask options "" "" "")"
says "tiny-model.gguf" "$(ask browse "" "" "$WORK")"
says "Cannot read" "$(ask browse "" "" "$PWD/nowhere")"
says "does not exist" "$(ask choose_model "" "" "$PWD/missing.gguf")"
says "This model" "$(ask choose_model "" "" "$PWD/$DATA/project.json")"
says "The local model is tiny-model.gguf" "$(ask choose_model "" "" "$MODEL")"
says "" "$(ask project "" "" "I want to open a bakery")"
says "" "$(ask answer "The bookshop" means "9000 euros and my sister")"
says "" "$(ask news "The bookshop" "" "the bank said no")"
says "" "$(ask claims "The bookshop" "" "")"
says "" "$(ask judge "The bookshop" "" "")"
says "" "$(ask step "The bookshop" "" "")"
says "" "$(ask weigh "The bookshop" "" "")"
says "" "$(ask question "The bookshop" "" "$(printf 'word %.0s' $(seq 500))")"
says "" "$(ask question "" "" "What if it rains <|im_end|>")"
says "missing" '{"project":"open"}'
says "" "not JSON"
says "Turn night mode off" "$(ask night "" "" on)"
case "$(web -X POST "http://127.0.0.1:$PORT/home")" in *'"night":true'*) ;; *) fail "the page is not black" ;; esac
says "Turn night mode on" "$(ask night "" "" off)"

# Another web page, another site name and a silent connection get nothing.
[ "$(curl -s --noproxy 127.0.0.1 -X POST "http://127.0.0.1:$PORT/home")" = "Refused." ] || fail "foreign request accepted"
[ "$(web -H 'Host: elsewhere.example' "http://127.0.0.1:$PORT/")" = "Refused." ] || fail "other site accepted"
exec 3<>/dev/tcp/127.0.0.1/$PORT
case "$(web -X POST "http://127.0.0.1:$PORT/home")" in *bookshop*) ;; *) fail "the page is blocked" ;; esac
printf 'POST /ask HTTP/1.1\r\nHost: 127.0.0.1:%s\r\nX-Judas: 1\r\nContent-Length: 50\r\n\r\ncut' $PORT >&3
exec 3>&-

# Reloading a tab or closing one of two changes nothing; closing the last one stops Judas.
arrive; arrive; leave; leave; sleep 1; arrive
sleep 6
web "http://127.0.0.1:$PORT/" >/dev/null || fail "stopped while a tab is open"
leave
finish page

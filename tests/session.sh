# What the sessions share: building Judas, asking him things, and refusing any leak at the end.
# Used by page.sh and conversation.sh, from the folder of the project.
MODE=${1:-valgrind}
free() { ! (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }
PORT=$((20000 + RANDOM % 10000 * 2))
until free $PORT && free $((PORT + 1)); do PORT=$((20000 + RANDOM % 10000 * 2)); done
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export JUDAS_HOME="$WORK/home"
FAILED=0
COUNT=0

if [ "$MODE" = asan ]; then
    hsy build src/main.hsy --emit-c -o "$WORK/judas" || exit 1
    cc -g -O1 -fsanitize=address,undefined -fno-sanitize-recover=undefined -fopenmp-simd -w "$WORK/judas.c" -o "$WORK/judas" -lm -lpthread || exit 1
    export ASAN_OPTIONS=detect_leaks=1:exitcode=99 UBSAN_OPTIONS=exitcode=99
    RUN="$WORK/judas"
else
    hsy build src/main.hsy -o "$WORK/judas" || exit 1
    RUN="valgrind -q --leak-check=full --show-leak-kinds=all --errors-for-leak-kinds=all --error-exitcode=99 $WORK/judas"
fi
# What the session needs before Judas opens.
if declare -F before >/dev/null; then before; fi
$RUN --no-browser --port $PORT >"$WORK/out" 2>&1 &
SERVER=$!

web() { curl -s --noproxy 127.0.0.1 -H 'X-Judas: 1' "$@"; }
for _ in $(seq 50); do web "http://127.0.0.1:$PORT/" >/dev/null && break; sleep 0.2; done

fail() { FAILED=$((FAILED + 1)); echo "FAILED: $1"; }
# The text expected in the answer, then what the page asks.
says() {
    COUNT=$((COUNT + 1))
    ANSWER=$(printf '%s' "$2" | web --data-binary @- "http://127.0.0.1:$PORT/ask")
    printf "%s" "$ANSWER" | grep -q -- "$1" || fail "“$1” missing from: $ANSWER"
    [ -n "$ANSWER" ] || fail "no answer to: $2"
}
# An action, a project, a part and a value.
ask() { python3 -I -c 'import json,sys; a=sys.argv; print(json.dumps(dict(action=a[1],project=a[2],part=a[3],value=a[4])))' "$@"; }
# A project looked at, then the files to read.
give() { python3 -I -c 'import json,os,sys; print(json.dumps(dict(action="import",project=sys.argv[1],files=[dict(name=os.path.basename(f),text=open(f).read()) for f in sys.argv[2:]])))' "$@"; }
# A tab is a connection that stays open; leaving is cutting it.
TABS=()
arrive() { curl -sN --noproxy 127.0.0.1 -H 'X-Judas: 1' -X POST "http://127.0.0.1:$PORT/stay" >/dev/null & TABS+=($!); sleep 0.5; }
leave() { kill "${TABS[-1]}"; wait "${TABS[-1]}" 2>/dev/null; unset 'TABS[-1]'; }

# Waits for Judas to stop by himself, and tells if everything went well.
finish() {
    wait $SERVER
    CODE=$?
    [ $CODE -eq 0 ] || { fail "code $CODE"; tail -n 40 "$WORK/out"; }
    echo "$1, $MODE: $COUNT requests, $FAILED failure(s)"
    [ $FAILED -eq 0 ]
}

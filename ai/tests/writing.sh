#!/bin/bash
# Has Paul use a model held by the other program, both with AddressSanitizer, then has that program write a little
# under valgrind, which also finds the leaks of a program stopped from outside, but is too slow for Paul's instructions.
# Usage: ai/tests/writing.sh FOLDER, a copy of Paul's repository; needs hsy, a C compiler, python3 and valgrind.
set -u
[ -f "${1:-}/tests/tiny_model.py" ] || { echo "Paul's repository is not in “${1:-}”: make check PAUL=its-folder"; exit 1; }
AI_SOURCES=$(cd "$(dirname "$0")/.." && pwd)
cd "$1" || exit 1
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
PORT=$((10000 + $$ % 3000 * 3)); AI_PORT=$((PORT + 1))
export PAUL_HOME="$WORK/home" PAUL_AI="http://127.0.0.1:$AI_PORT"
export ASAN_OPTIONS=detect_leaks=1:exitcode=99 UBSAN_OPTIONS=exitcode=99
FAILED=0

# Builds the program of a folder under a name, watched by the sanitizers.
build() { (cd "$1" && hsy build src/main.hsy --emit-c -o "$WORK/$2") && cc -g -O1 -fsanitize=address,undefined -fno-sanitize-recover=undefined -fopenmp-simd -w "$WORK/$2.c" -o "$WORK/$2" -lm -lpthread; }
build . paul & BUILDING=$!
build "$AI_SOURCES" ai && (cd "$AI_SOURCES" && hsy build src/main.hsy -o "$WORK/ai-plain") || exit 1
wait $BUILDING || exit 1
python3 -I tests/tiny_model.py "$WORK/later.gguf" || exit 1

web() { curl -s --noproxy '*' "$@"; }
fail() { FAILED=$((FAILED + 1)); echo "FAILED, $1"; }
# What is checked, the text expected, then the text obtained.
says() { case "$3" in *"$2"*) ;; *) fail "$1: “$2” missing from: $3" ;; esac; }
never() { case "$3" in *"$2"*) fail "$1: “$2” is in: $3" ;; esac; }
# An action, a concept, a place and a value.
ask() { python3 -I -c 'import json,sys; a=sys.argv; print(json.dumps(dict(action=a[1],concept=a[2],place=a[3],value=a[4])))' "$@" | web -H 'X-Paul: 1' --data-binary @- "http://127.0.0.1:$PORT/ask"; }
home() { web -H 'X-Paul: 1' -X POST "http://127.0.0.1:$PORT/home" | tr -d ' '; }
until_says() { for _ in $(seq 400); do case "$(eval "$2")" in *"$1"*) return ;; esac; sleep 0.3; done; fail "“$1” never came from: $2"; }

"$WORK/ai" "$WORK/model.gguf" "$WORK/readings" --port $AI_PORT >"$WORK/ai.out" 2>&1 &
AI=$!
until_says '"ready"' "web $PAUL_AI/health"
"$WORK/paul" --no-browser --port $PORT >"$WORK/paul.out" 2>&1 &
PAUL=$!
until_says "Paul" "web http://127.0.0.1:$PORT/"
curl -sN --noproxy '*' -H 'X-Paul: 1' -X POST "http://127.0.0.1:$PORT/stay" >/dev/null &
TAB=$!
sleep 1
says "waiting for the model" '"preparing":true' "$(home)"
says "a concept too early" "still getting ready" "$(ask question "" "" Justice)"
says "the menu" "The model answers from" "$(ask options "" "" "")"
never "the menu" "Choose a model" "$(ask options "" "" "")"
says "a model is not chosen here" "chosen where it runs" "$(ask choose_model "" "" "$WORK/later.gguf")"

mv "$WORK/later.gguf" "$WORK/model.gguf"
until_says '"preparing":false' home
[ "$(ls "$WORK/readings" | grep -c '^paul-')" = 4 ] || fail "the instructions read ahead are $(ls "$WORK/readings")"
ask import "" "" "$(cat tests/data/bread.json)" >/dev/null
# This tiny model writes nonsense, only the path matters: Paul may say that he could not divide.
says "a division" '"concept":"Bread"' "$(ask divide Bread 3 "")"
SAID=$(ask question Bread 2 "I do not agree with the trapped gas")
says "a discussion" '"title"' "$SAID"
for problem in "not answering" "as expected" "stopped on the way" "getting ready"; do never "a discussion" "$problem" "$SAID"; done

valgrind -q --leak-check=full --errors-for-leak-kinds=definite,indirect --show-leak-kinds=definite,indirect \
    "$WORK/ai-plain" "$WORK/model.gguf" "$WORK/plain-readings" --port $((AI_PORT + 1)) >"$WORK/plain.out" 2>&1 &
PLAIN=$!
until_says '"ready":true' "web http://127.0.0.1:$((AI_PORT + 1))/health | tr -d ' '"
write() { web -d "$1" "http://127.0.0.1:$((AI_PORT + 1))/write"; }
SHORT='{"owner":"paul","name":"small","rules":"Say something.","words":[],"short":false,"text":"bread","first":"1.","most":8,"freedom":0}'
FIRST=$(write "$SHORT")
says "a text written" '"problem":""' "$(tr -d ' ' <<<"$FIRST")"
never "a text written" '"written":""' "$(tr -d ' ' <<<"$FIRST")"
write "${SHORT/bread/water}" >/dev/null
says "the same text after another" "$FIRST" "$(write "$SHORT")"
says "too much to write" "too long" "$(write "${SHORT/\"most\":8/\"most\":18446744073709551615}")"
says "less than nothing to write" '"problem"' "$(write "${SHORT/\"most\":8/\"most\":-1}")"
ask night "" "" on >/dev/null
grep -q http "$PAUL_HOME/options.json" && fail "the address was saved"

kill $AI $PLAIN; wait $AI $PLAIN 2>/dev/null
cat "$WORK/ai.out" "$WORK/plain.out" | grep -A 30 "ERROR: \|runtime error\|definitely lost\|Invalid\|uninitialised" && fail "the program that holds the model has the problems above"
says "the model is gone" "is not answering" "$(ask question "" "" "Justice")"
kill $TAB
wait $PAUL; CODE=$?
[ $CODE = 0 ] || { fail "Paul ended with $CODE"; tail -n 40 "$WORK/paul.out"; }
echo "a model held elsewhere that writes: $FAILED failure(s)"
[ $FAILED = 0 ]

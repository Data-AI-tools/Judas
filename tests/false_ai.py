"""Passes for the program that holds the model, and answers as a good one would, for tests/conversation.sh.

It sorts by looking for the words in the text, and writes what each of Judas's instructions asks for.
Usage: python3 tests/false_ai.py <port>
"""
import http.server
import json
import sys

CARDS = {
    "bookshop": "Bookshop\nGoal: Open a bookshop in Nantes\nDeadline: soon\nMeans: missing\nDone: missing",
    "castle": "Castle\nGoal: Buy a castle\nDeadline: March 2020\nMeans: 100 euros\nDone: You saw a castle.",
    "invented": "Sigrun's boat\nGoal: Sell 5000 books\nDeadline: missing\nMeans: missing\nDone: missing",
}


def write(name, text):
    said = text.rsplit("They say: ", 1)[-1].rsplit("They ask: ", 1)[-1].strip()
    if name == "cards":
        asked = "Judas asked" in text
        return " " + ("missing\nDeadline: June 2099" if asked and "june" in said else "missing" if asked else CARDS.get(said.split()[-1], "Test\nGoal: missing"))
    if name == "claims":
        return " Enough people will buy the books.\n2. You can find a place you can pay.\n3. A captain needs 9000 puppets.\n4. Unfin"
    if name == "steps":
        return " Ask 20 people at the market to pay now.\nLeverage: Your weekends are free, and the market is on Saturday.\nRisk 1: They say yes and do not pay | Take the money at once.\nRisk 2: It rains | Buy the 5000 seats of the hall."
    if name == "verdicts":
        return " You have a dream — and no buyer. Show me one. And th"
    if name == "sparks":
        return " Now we're talking! People pay, and that is a fact."
    if name == "answers":
        return " It would cost 77777 euros." if "cost" in said else " No. Nobody has paid yet."
    if name == "facts":
        return " " + said.replace("I ", "You ", 1) + ".\nMore"
    return " " + said


def sort(name, words, text):
    if name == "clarity":
        return words.index("vague" if "soon" in text.lower() or "some" in text else "clear")
    if name == "harms":
        return words.index("harm" if "weapon" in text else "fine")
    if name == "proofs":
        claim, fact = text.split(" Fact: ")
        if "buy" not in claim:
            return words.index("nothing")
        return words.index("against" if "goes down" in fact or "nobody" in fact else "supports" if "paid" in fact or "goes up" in fact else "nothing")
    if name == "subjects":
        return words.index("yes" if "buy" in text.split(" Fact: ")[0] else "no")
    if name == "fits":
        return words.index("realistic")
    if name == "requests" and text.startswith("I want"):
        return words.index("project")
    return next((i for i, word in enumerate(words) if text.startswith(word)), 0)


class Answers(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        asked = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        found = {"ready": True, "position": 0, "problem": "", "written": ""}
        if self.path == "/sort":
            found["position"] = sort(asked["name"], asked["words"], asked["text"])
        if self.path == "/write":
            found["written"] = write(asked["name"], asked["text"])
        body = json.dumps(found).encode()
        self.send_response(200)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *_):
        pass


http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), Answers).serve_forever()

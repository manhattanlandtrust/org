# METADATA
# title: "Investing MLT’s funds"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#investing-mlts-funds"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "investing-mlts-funds"
#     title: "Investing MLT’s funds"
#     comments: "file://./comments.md#investing-mlts-funds"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT’s funds"
#     action: "be invested"
#     facts:
#       - id: "board-approved"
#         type: "yes-no"
#         label: "the Board decided it was desirable"
#         negative: "the Board has not decided on it"
#     requirements:
#       - id: "board"
#         condition: {match: "all", tests: [{fact: "board-approved", is: true}]}
#         reason: "The Board decides how MLT’s funds are kept and invested."
#     standard: "finances.fairgarden.org/policies/investments"
#     setBy: ["the-boards-investments"]
package handbook.mlt.policies["investing-mlts-funds"]

import rego.v1

# METADATA
# title: "Investing MLT’s funds"
# description: >-
#   MLT’s funds may be invested only if the Board decided it was desirable.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "board-approved"
#   standard: "finances.fairgarden.org/policies/investments"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# board-approved: whether the Board decided it was desirable; true or false
told_fact("board-approved") := input.facts["board-approved"] if is_boolean(input.facts["board-approved"])

fact_pairs contains ["board-approved", value] if value := told_fact("board-approved")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["board-approved"] if not "board-approved" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Board decided it was desirable
met contains "board" if facts["board-approved"] == true

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     board: "The Board decides how MLT’s funds are kept and invested."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "Paying a Director"
# description: >-
#   Directors and officers give their time: they are paid nothing
#   but what serving costs them.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#paying-a-director"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "paying-a-director"
#     title: "Paying a Director"
#     comments: "file://./comments.md#paying-a-director"
#     kind: "permission"
#     topic: "money"
#     subject: "A payment to a Director or officer"
#     action: "be made"
#     facts:
#       - id: "reasonable-expense"
#         type: "yes-no"
#         label: "it is a reasonable expense they had serving MLT"
#         negative: "it is pay for their time"
#       - id: "board-approved"
#         type: "yes-no"
#         label: "the Board decided it was reasonable"
#         negative: "the Board has not decided it was reasonable"
#     requirements:
#       - id: "expenses"
#         condition:
#           match: "all"
#           tests: [{fact: "reasonable-expense", is: true}]
#         reason: "Directors and officers are paid nothing for serving,
#           only reasonable expenses."
#       - id: "board"
#         condition: {match: "all", tests: [{fact: "board-approved", is: true}]}
#         reason: "The Board decides what is reasonable."
#     standard: "finances.fairgarden.org/policies/compensation"
#     setBy: ["the-boards-reimbursable-expenses"]
package handbook.mlt.policies["paying-a-director"]

import rego.v1

# METADATA
# title: "Paying a Director"
# description: >-
#   A payment to a Director or officer may be made only
#   if all of these are true:
#
#   (a) it is a reasonable expense they had serving MLT;
#
#   (b) the Board decided it was reasonable.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "reasonable-expense"
#     - "board-approved"
#   standard: "finances.fairgarden.org/policies/compensation"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# reasonable-expense: whether it is a reasonable expense they had serving MLT;
# true or false
# board-approved: whether the Board decided it was reasonable; true or false
told_fact("reasonable-expense") := input.facts["reasonable-expense"] if is_boolean(input.facts["reasonable-expense"])

told_fact("board-approved") := input.facts["board-approved"] if is_boolean(input.facts["board-approved"])

fact_pairs contains [id, value] if {
	some id in ["reasonable-expense", "board-approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["reasonable-expense", "board-approved"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is a reasonable expense they had serving MLT
met contains "expenses" if facts["reasonable-expense"] == true

# (b) the Board decided it was reasonable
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
#     expenses: "Directors and officers are paid nothing for serving,
#       only reasonable expenses."
#     board: "The Board decides what is reasonable."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

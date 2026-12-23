# METADATA
# title: "Approving a standing committee’s members"
# description: >-
#   The President puts a committee together, and the Board has a say in
#   who is on it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#approving-a-standing-committees-members"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "approving-a-standing-committees-members"
#     title: "Approving a standing committee’s members"
#     comments: "file://./comments.md#approving-a-standing-committees-members"
#     kind: "permission"
#     topic: "officers"
#     subject: "Someone the President appointed to a standing committee"
#     action: "take their place on it"
#     facts:
#       - id: "board-approved"
#         type: "yes-no"
#         label: "the Board approved them"
#         negative: "the Board has not approved them"
#     requirements:
#       - id: "board-approved"
#         condition: {match: "all", tests: [{fact: "board-approved", is: true}]}
#         reason: "The Board approves the members of any standing committee
#           appointed by the President."
package handbook.mlt.policies["approving-a-standing-committees-members"]

import rego.v1

# METADATA
# title: "Approving a standing committee’s members"
# description: >-
#   Someone the President appointed to a standing committee may take their place
#   on it only if the Board approved them.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "board-approved"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# board-approved: whether the Board approved them; true or false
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

# (a) the Board approved them
met contains "board-approved" if facts["board-approved"] == true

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
#     "board-approved": "The Board approves the members of any standing
#       committee appointed by the President."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

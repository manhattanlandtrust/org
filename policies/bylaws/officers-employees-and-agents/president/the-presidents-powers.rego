# METADATA
# title: "The President’s powers"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-presidents-powers"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-presidents-powers"
#     title: "The President’s powers"
#     comments: "file://./comments.md#the-presidents-powers"
#     kind: "permission"
#     topic: "officers"
#     subject: "Something the President does for MLT"
#     verb: "is"
#     action: "within the President’s powers"
#     facts:
#       - id: "board-authorized-it"
#         type: "yes-no"
#         label: "the Board authorized it, generally or for this,
#           or it is a duty of the office"
#         negative: "the Board did not authorize it"
#       - id: "board-kept-informed"
#         type: "yes-no"
#         label: "the President keeps the Board fully informed of it"
#         negative: "the Board does not know of it"
#     requirements:
#       - id: "authorized"
#         condition:
#           match: "all"
#           tests: [{fact: "board-authorized-it", is: true}]
#         reason: "The President acts for MLT as the Board authorizes."
#       - id: "informed"
#         condition:
#           match: "all"
#           tests: [{fact: "board-kept-informed", is: true}]
#         reason: "The President keeps the Board fully informed."
package handbook.mlt.policies["the-presidents-powers"]

import rego.v1

# METADATA
# title: "The President’s powers"
# description: >-
#   Something the President does for MLT is within the President’s powers only
#   if all of these are true:
#
#   (a) the Board authorized it, generally or for this,
#   or it is a duty of the office;
#
#   (b) the President keeps the Board fully informed of it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "board-authorized-it"
#     - "board-kept-informed"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# board-authorized-it: whether the Board authorized it, generally or for this,
# or it is a duty of the office; true or false
# board-kept-informed: whether the President keeps the Board fully informed of
# it; true or false
told_fact("board-authorized-it") := input.facts["board-authorized-it"] if is_boolean(input.facts["board-authorized-it"])

told_fact("board-kept-informed") := input.facts["board-kept-informed"] if is_boolean(input.facts["board-kept-informed"])

fact_pairs contains [id, value] if {
	some id in ["board-authorized-it", "board-kept-informed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["board-authorized-it", "board-kept-informed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Board authorized it, generally or for this,
#     or it is a duty of the office
met contains "authorized" if facts["board-authorized-it"] == true

# (b) the President keeps the Board fully informed of it
met contains "informed" if facts["board-kept-informed"] == true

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
#     authorized: "The President acts for MLT as the Board authorizes."
#     informed: "The President keeps the Board fully informed."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "Paying officers and staff"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#paying-officers-and-staff"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "paying-officers-and-staff"
#     title: "Paying officers and staff"
#     comments: "file://./comments.md#paying-officers-and-staff"
#     kind: "permission"
#     topic: "money"
#     subject: "Pay for serving MLT"
#     action: "be given"
#     facts:
#       - id: "to-an-officer"
#         type: "yes-no"
#         label: "it goes to an officer"
#         negative: "it goes to an employee or agent"
#       - id: "majority-authorized"
#         type: "yes-no"
#         label: "a majority of the Board authorized it"
#         negative: "a majority of the Board has not authorized it"
#     requirements:
#       - id: "not-officers"
#         condition: {match: "all", tests: [{fact: "to-an-officer", is: false}]}
#         reason: "Officers are never paid for serving."
#       - id: "authorized"
#         condition:
#           match: "all"
#           tests: [{fact: "majority-authorized", is: true}]
#         reason: "A majority of the Board authorizes any pay."
package handbook.mlt.policies["paying-officers-and-staff"]

import rego.v1

# METADATA
# title: "Paying officers and staff"
# description: >-
#   Pay for serving MLT may be given only if all of these are true:
#
#   (a) it goes to an employee or agent;
#
#   (b) a majority of the Board authorized it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "to-an-officer"
#     - "majority-authorized"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# to-an-officer: whether it goes to an officer; true or false
# majority-authorized: whether a majority of the Board authorized it;
# true or false
told_fact("to-an-officer") := input.facts["to-an-officer"] if is_boolean(input.facts["to-an-officer"])

told_fact("majority-authorized") := input.facts["majority-authorized"] if is_boolean(input.facts["majority-authorized"])

fact_pairs contains [id, value] if {
	some id in ["to-an-officer", "majority-authorized"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["to-an-officer", "majority-authorized"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it goes to an employee or agent
met contains "not-officers" if facts["to-an-officer"] == false

# (b) a majority of the Board authorized it
met contains "authorized" if facts["majority-authorized"] == true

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
#     "not-officers": "Officers are never paid for serving."
#     authorized: "A majority of the Board authorizes any pay."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

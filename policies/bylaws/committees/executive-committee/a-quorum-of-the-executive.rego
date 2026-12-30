# METADATA
# title: "A quorum of the Executive Committee"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-quorum-of-the-executive-committee"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-quorum-of-the-executive"
#     title: "A quorum of the Executive Committee"
#     comments: "file://./comments.md#a-quorum-of-the-executive-committee"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A meeting of the Executive Committee"
#     verb: "is"
#     action: "quorate"
#     facts:
#       - id: "present"
#         type: "number"
#         label: "the number of Executive Committee members present"
#       - id: "officers-present"
#         type: "number"
#         label: "the number of officers present"
#     requirements:
#       - id: "three"
#         condition:
#           match: "all"
#           tests: [{fact: "present", compare: "at-least", to: {number: 3}}]
#         reason: "It takes at least three members of the Executive Committee."
#       - id: "two-officers"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "officers-present", compare: "at-least", to: {number: 2}}
#         reason: "At least two of those there have to be officers."
#     covers: "leading"
package handbook.mlt.policies["a-quorum-of-the-executive"]

import rego.v1

# METADATA
# title: "A quorum of the Executive Committee"
# description: >-
#   A meeting of the Executive Committee is quorate only
#   if all of these are true:
#
#   (a) the number of Executive Committee members present is at least 3;
#
#   (b) the number of officers present is at least 2.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "present"
#     - "officers-present"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# present: the number of Executive Committee members present; a number
# officers-present: the number of officers present; a number
told_fact("present") := input.facts.present if is_number(input.facts.present)

told_fact("officers-present") := input.facts["officers-present"] if is_number(input.facts["officers-present"])

fact_pairs contains [id, value] if {
	some id in ["present", "officers-present"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["present", "officers-present"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Executive Committee members present is at least 3
met contains "three" if facts.present >= 3

# (b) the number of officers present is at least 2
met contains "two-officers" if facts["officers-present"] >= 2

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
#     three: "It takes at least three members of the Executive Committee."
#     "two-officers": "At least two of those there have to be officers."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

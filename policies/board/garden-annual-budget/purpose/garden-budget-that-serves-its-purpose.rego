# METADATA
# title: "A budget that serves its purpose"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-budget-that-serves-its-purpose"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-budget-that-serves-its-purpose"
#     title: "A budget that serves its purpose"
#     comments: "file://./comments.md#a-budget-that-serves-its-purpose"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s annual budget"
#     verb: "is"
#     action: "as it should be"
#     facts:
#       - id: "responsible"
#         type: "yes-no"
#         label: "it uses funds responsibly"
#         negative: "it spends without care"
#       - id: "in-line"
#         type: "yes-no"
#         label: "it is in line with the garden’s mission and the FSA"
#         negative: "it is outside them"
#     requirements:
#       - id: "responsible"
#         condition: {match: "all", tests: [{fact: "responsible", is: true}]}
#         reason: "Funds are used responsibly."
#       - id: "in-line"
#         condition: {match: "all", tests: [{fact: "in-line", is: true}]}
#         reason: "In line with the Garden’s mission and the FSA."
#     bindsFollowers: true
package handbook.mlt.policies["garden-budget-that-serves-its-purpose"]

import rego.v1

# METADATA
# title: "A budget that serves its purpose"
# description: >-
#   A garden’s annual budget is as it should be only if all of these are true:
#
#   (a) it uses funds responsibly;
#
#   (b) it is in line with the garden’s mission and the FSA.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "responsible"
#     - "in-line"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# responsible: whether it uses funds responsibly; true or false
# in-line: whether it is in line with the garden’s mission and the FSA;
# true or false
told_fact("responsible") := input.facts.responsible if is_boolean(input.facts.responsible)

told_fact("in-line") := input.facts["in-line"] if is_boolean(input.facts["in-line"])

fact_pairs contains [id, value] if {
	some id in ["responsible", "in-line"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["responsible", "in-line"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it uses funds responsibly
met contains "responsible" if facts.responsible == true

# (b) it is in line with the garden’s mission and the FSA
met contains "in-line" if facts["in-line"] == true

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
#     responsible: "Funds are used responsibly."
#     "in-line": "In line with the Garden’s mission and the FSA."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

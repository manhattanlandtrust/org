# METADATA
# title: "Budgeting well"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#budgeting-well"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-budgeting-well"
#     title: "Budgeting well"
#     comments: "file://./comments.md#budgeting-well"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s budgeting"
#     verb: "is"
#     action: "done well"
#     facts:
#       - id: "stakeholders-involved"
#         type: "yes-no"
#         label: "several members took part"
#         negative: "one person did it alone"
#       - id: "contingency"
#         type: "yes-no"
#         label: "it has a contingency reserve"
#         negative: "it has no reserve"
#       - id: "decisions-documented"
#         type: "yes-no"
#         label: "its decisions are documented"
#         negative: "nothing is written down"
#     requirements:
#       - id: "stakeholders-involved"
#         condition:
#           match: "all"
#           tests: [{fact: "stakeholders-involved", is: true}]
#         reason: "Involve stakeholders."
#       - id: "contingency"
#         condition: {match: "all", tests: [{fact: "contingency", is: true}]}
#         reason: "Build in flexibility."
#       - id: "decisions-documented"
#         condition:
#           match: "all"
#           tests: [{fact: "decisions-documented", is: true}]
#         reason: "Document decisions."
#     bindsFollowers: true
package handbook.mlt.policies["garden-budgeting-well"]

import rego.v1

# METADATA
# title: "Budgeting well"
# description: >-
#   A garden’s budgeting is done well only if all of these are true:
#
#   (a) several members took part;
#
#   (b) it has a contingency reserve;
#
#   (c) its decisions are documented.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "stakeholders-involved"
#     - "contingency"
#     - "decisions-documented"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# stakeholders-involved: whether several members took part; true or false
# contingency: whether it has a contingency reserve; true or false
# decisions-documented: whether its decisions are documented; true or false
told_fact("stakeholders-involved") := input.facts["stakeholders-involved"] if {
	is_boolean(input.facts["stakeholders-involved"])
}

told_fact("contingency") := input.facts.contingency if is_boolean(input.facts.contingency)

told_fact("decisions-documented") := input.facts["decisions-documented"] if {
	is_boolean(input.facts["decisions-documented"])
}

fact_pairs contains [id, value] if {
	some id in ["stakeholders-involved", "contingency", "decisions-documented"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["stakeholders-involved", "contingency", "decisions-documented"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) several members took part
met contains "stakeholders-involved" if facts["stakeholders-involved"] == true

# (b) it has a contingency reserve
met contains "contingency" if facts.contingency == true

# (c) its decisions are documented
met contains "decisions-documented" if facts["decisions-documented"] == true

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
#     "stakeholders-involved": "Involve stakeholders."
#     contingency: "Build in flexibility."
#     "decisions-documented": "Document decisions."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

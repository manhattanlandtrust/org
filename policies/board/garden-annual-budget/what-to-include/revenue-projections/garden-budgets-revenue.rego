# METADATA
# title: "A budget’s revenue"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-budgets-revenue"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-budgets-revenue"
#     title: "A budget’s revenue"
#     comments: "file://./comments.md#a-budgets-revenue"
#     kind: "permission"
#     topic: "money"
#     subject: "A budget’s revenue projections"
#     verb: "are"
#     action: "complete"
#     facts:
#       - id: "all-sources"
#         type: "yes-no"
#         label: "they list every expected source of income"
#         negative: "a source is left out"
#       - id: "grounded"
#         type: "yes-no"
#         label: "they are estimated from past years or realistic projections"
#         negative: "they are guesses"
#     requirements:
#       - id: "all-sources"
#         condition: {match: "all", tests: [{fact: "all-sources", is: true}]}
#         reason: "List all anticipated sources."
#       - id: "grounded"
#         condition: {match: "all", tests: [{fact: "grounded", is: true}]}
#         reason: "Estimates rest on past data or realistic projections."
#     bindsFollowers: true
package handbook.mlt.policies["garden-budgets-revenue"]

import rego.v1

# METADATA
# title: "A budget’s revenue"
# description: >-
#   A budget’s revenue projections are complete only if all of these are true:
#
#   (a) they list every expected source of income;
#
#   (b) they are estimated from past years or realistic projections.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "all-sources"
#     - "grounded"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# all-sources: whether they list every expected source of income; true or false
# grounded: whether they are estimated from past years or realistic projections;
# true or false
told_fact("all-sources") := input.facts["all-sources"] if is_boolean(input.facts["all-sources"])

told_fact("grounded") := input.facts.grounded if is_boolean(input.facts.grounded)

fact_pairs contains [id, value] if {
	some id in ["all-sources", "grounded"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["all-sources", "grounded"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they list every expected source of income
met contains "all-sources" if facts["all-sources"] == true

# (b) they are estimated from past years or realistic projections
met contains "grounded" if facts.grounded == true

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
#     "all-sources": "List all anticipated sources."
#     grounded: "Estimates rest on past data or realistic projections."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

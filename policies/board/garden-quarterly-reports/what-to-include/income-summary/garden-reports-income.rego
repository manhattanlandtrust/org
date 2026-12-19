# METADATA
# title: "A report’s income"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-reports-income"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-reports-income"
#     title: "A report’s income"
#     comments: "file://./comments.md#a-reports-income"
#     kind: "permission"
#     topic: "money"
#     subject: "A quarterly report’s income summary"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "all-sources"
#         type: "yes-no"
#         label: "it lists every source of income"
#         negative: "a source is missing"
#       - id: "totals-and-dates"
#         type: "yes-no"
#         label: "it gives totals and the dates received"
#         negative: "totals or dates are missing"
#       - id: "check-copies"
#         type: "yes-no"
#         label: "a scanned copy of every check is attached"
#         negative: "check copies are missing"
#     requirements:
#       - id: "all-sources"
#         condition: {match: "all", tests: [{fact: "all-sources", is: true}]}
#         reason: "List all sources of income."
#       - id: "totals-and-dates"
#         condition:
#           match: "all"
#           tests: [{fact: "totals-and-dates", is: true}]
#         reason: "Include totals and dates."
#       - id: "check-copies"
#         condition: {match: "all", tests: [{fact: "check-copies", is: true}]}
#         reason: "Attach copies of any checks."
#     bindsFollowers: true
package handbook.mlt.policies["garden-reports-income"]

import rego.v1

# METADATA
# title: "A report’s income"
# description: >-
#   A quarterly report’s income summary is complete only
#   if all of these are true:
#
#   (a) it lists every source of income;
#
#   (b) it gives totals and the dates received;
#
#   (c) a scanned copy of every check is attached.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "all-sources"
#     - "totals-and-dates"
#     - "check-copies"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# all-sources: whether it lists every source of income; true or false
# totals-and-dates: whether it gives totals and the dates received;
# true or false
# check-copies: whether a scanned copy of every check is attached; true or false
told_fact("all-sources") := input.facts["all-sources"] if is_boolean(input.facts["all-sources"])

told_fact("totals-and-dates") := input.facts["totals-and-dates"] if is_boolean(input.facts["totals-and-dates"])

told_fact("check-copies") := input.facts["check-copies"] if is_boolean(input.facts["check-copies"])

fact_pairs contains [id, value] if {
	some id in ["all-sources", "totals-and-dates", "check-copies"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["all-sources", "totals-and-dates", "check-copies"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it lists every source of income
met contains "all-sources" if facts["all-sources"] == true

# (b) it gives totals and the dates received
met contains "totals-and-dates" if facts["totals-and-dates"] == true

# (c) a scanned copy of every check is attached
met contains "check-copies" if facts["check-copies"] == true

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
#     "all-sources": "List all sources of income."
#     "totals-and-dates": "Include totals and dates."
#     "check-copies": "Attach copies of any checks."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

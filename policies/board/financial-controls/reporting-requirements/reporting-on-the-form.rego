# METADATA
# title: "Reporting on the form"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reporting-on-the-form"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "reporting-on-the-form"
#     title: "Reporting on the form"
#     comments: "file://./comments.md#reporting-on-the-form"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden under Option A"
#     verb: "is"
#     action: "reporting as the form says"
#     facts:
#       - id: "quarterly-summaries"
#         type: "yes-no"
#         label: "it sends quarterly financial summaries"
#         negative: "it sends none"
#       - id: "budget-on-time"
#         type: "yes-no"
#         label: "its annual budget is in by the date the form gives"
#         negative: "its budget is late"
#     requirements:
#       - id: "quarterly-summaries"
#         condition:
#           match: "all"
#           tests: [{fact: "quarterly-summaries", is: true}]
#         reason: "Quarterly summaries."
#       - id: "budget-on-time"
#         condition: {match: "all", tests: [{fact: "budget-on-time", is: true}]}
#         reason: "The annual budget by its date."
#     bindsFollowers: true
package handbook.mlt.policies["reporting-on-the-form"]

import rego.v1

# METADATA
# title: "Reporting on the form"
# description: >-
#   A garden under Option A is reporting as the form says only
#   if all of these are true:
#
#   (a) it sends quarterly financial summaries;
#
#   (b) its annual budget is in by the date the form gives.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "quarterly-summaries"
#     - "budget-on-time"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# quarterly-summaries: whether it sends quarterly financial summaries;
# true or false
# budget-on-time: whether its annual budget is in by the date the form gives;
# true or false
told_fact("quarterly-summaries") := input.facts["quarterly-summaries"] if is_boolean(input.facts["quarterly-summaries"])

told_fact("budget-on-time") := input.facts["budget-on-time"] if is_boolean(input.facts["budget-on-time"])

fact_pairs contains [id, value] if {
	some id in ["quarterly-summaries", "budget-on-time"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["quarterly-summaries", "budget-on-time"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it sends quarterly financial summaries
met contains "quarterly-summaries" if facts["quarterly-summaries"] == true

# (b) its annual budget is in by the date the form gives
met contains "budget-on-time" if facts["budget-on-time"] == true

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
#     "quarterly-summaries": "Quarterly summaries."
#     "budget-on-time": "The annual budget by its date."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

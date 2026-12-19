# METADATA
# title: "Reviewing a draft budget"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reviewing-a-draft-budget"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-reviewing-a-budget"
#     title: "Reviewing a draft budget"
#     comments: "file://./comments.md#reviewing-a-draft-budget"
#     kind: "permission"
#     topic: "money"
#     subject: "A draft budget"
#     verb: "is"
#     action: "reviewed"
#     facts:
#       - id: "past-reports-reviewed"
#         type: "yes-no"
#         label: "past financial reports were reviewed for it"
#         negative: "nobody looked at past reports"
#       - id: "supports-mission"
#         type: "yes-no"
#         label: "its spending supports the garden’s mission, within limits"
#         negative: "some spending is outside the mission or limits"
#     requirements:
#       - id: "past-reports-reviewed"
#         condition:
#           match: "all"
#           tests: [{fact: "past-reports-reviewed", is: true}]
#         reason: "Review past reports to inform it."
#       - id: "supports-mission"
#         condition:
#           match: "all"
#           tests: [{fact: "supports-mission", is: true}]
#         reason: "Spending supports the mission, within limits."
#     bindsFollowers: true
package handbook.mlt.policies["garden-reviewing-a-budget"]

import rego.v1

# METADATA
# title: "Reviewing a draft budget"
# description: >-
#   A draft budget is reviewed only if all of these are true:
#
#   (a) past financial reports were reviewed for it;
#
#   (b) its spending supports the garden’s mission, within limits.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "past-reports-reviewed"
#     - "supports-mission"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# past-reports-reviewed: whether past financial reports were reviewed for it;
# true or false
# supports-mission: whether its spending supports the garden’s mission,
# within limits; true or false
told_fact("past-reports-reviewed") := input.facts["past-reports-reviewed"] if {
	is_boolean(input.facts["past-reports-reviewed"])
}

told_fact("supports-mission") := input.facts["supports-mission"] if is_boolean(input.facts["supports-mission"])

fact_pairs contains [id, value] if {
	some id in ["past-reports-reviewed", "supports-mission"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["past-reports-reviewed", "supports-mission"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) past financial reports were reviewed for it
met contains "past-reports-reviewed" if facts["past-reports-reviewed"] == true

# (b) its spending supports the garden’s mission, within limits
met contains "supports-mission" if facts["supports-mission"] == true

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
#     "past-reports-reviewed": "Review past reports to inform it."
#     "supports-mission": "Spending supports the mission, within limits."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

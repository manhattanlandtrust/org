# METADATA
# title: "The annual budget"
# description: >-
#   A garden plans its year, and spends what its members agreed to,
#   in line with its mission and the Fiscal Sponsorship Agreement.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-annual-budget"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-annual-budget"
#     title: "The annual budget"
#     comments: "file://./comments.md#the-annual-budget"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s annual budget"
#     verb: "is"
#     action: "ready for MLT"
#     facts:
#       - id: "covers-the-fiscal-year"
#         type: "yes-no"
#         label: "it covers MLT’s whole fiscal year, from May 1 to April 30"
#         negative: "it does not cover the whole fiscal year"
#       - id: "has-every-part"
#         type: "yes-no"
#         label: "it has projected income, expenses by category,
#           the surplus or deficit, and the reasons behind it"
#         negative: "some of the projections or the reasons are missing"
#       - id: "approved"
#         type: "yes-no"
#         label: "the garden approved it, by a vote at a meeting
#           or its own way of deciding"
#         negative: "the garden has not approved it"
#       - id: "sent-by-due-date"
#         type: "yes-no"
#         label: "it went to MLT by the date in the garden’s financial controls"
#         negative: "it did not go to MLT by the date in the garden’s
#           financial controls"
#     requirements:
#       - id: "whole-year"
#         condition:
#           match: "all"
#           tests: [{fact: "covers-the-fiscal-year", is: true}]
#       - id: "every-part"
#         condition: {match: "all", tests: [{fact: "has-every-part", is: true}]}
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "approved", is: true}]}
#         reason: "The garden approves its budget before it goes to MLT."
#       - id: "on-time"
#         condition:
#           match: "all"
#           tests: [{fact: "sent-by-due-date", is: true}]
#         reason: "It goes to MLT well before the new fiscal year,
#           by the date MLT set for the garden."
#     standard: "finances.fairgarden.org/policies/budget"
#     bindsFollowers: true
package handbook.mlt.policies["garden-annual-budget"]

import rego.v1

# METADATA
# title: "The annual budget"
# description: >-
#   A garden’s annual budget is ready for MLT only if all of these are true:
#
#   (a) it covers MLT’s whole fiscal year, from May 1 to April 30;
#
#   (b) it has projected income, expenses by category, the surplus or deficit,
#   and the reasons behind it;
#
#   (c) the garden approved it, by a vote at a meeting
#   or its own way of deciding;
#
#   (d) it went to MLT by the date in the garden’s financial controls.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "covers-the-fiscal-year"
#     - "has-every-part"
#     - "approved"
#     - "sent-by-due-date"
#   standard: "finances.fairgarden.org/policies/budget"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# covers-the-fiscal-year: whether it covers MLT’s whole fiscal year,
# from May 1 to April 30; true or false
# has-every-part: whether it has projected income, expenses by category,
# the surplus or deficit, and the reasons behind it; true or false
# approved: whether the garden approved it, by a vote at a meeting
# or its own way of deciding; true or false
# sent-by-due-date: whether it went to MLT by the date in the garden’s financial
# controls; true or false
told_fact("covers-the-fiscal-year") := input.facts["covers-the-fiscal-year"] if {
	is_boolean(input.facts["covers-the-fiscal-year"])
}

told_fact("has-every-part") := input.facts["has-every-part"] if is_boolean(input.facts["has-every-part"])

told_fact("approved") := input.facts.approved if is_boolean(input.facts.approved)

told_fact("sent-by-due-date") := input.facts["sent-by-due-date"] if is_boolean(input.facts["sent-by-due-date"])

fact_pairs contains [id, value] if {
	some id in ["covers-the-fiscal-year", "has-every-part", "approved", "sent-by-due-date"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["covers-the-fiscal-year", "has-every-part", "approved", "sent-by-due-date"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it covers MLT’s whole fiscal year, from May 1 to April 30
met contains "whole-year" if facts["covers-the-fiscal-year"] == true

# (b) it has projected income, expenses by category, the surplus or deficit,
#     and the reasons behind it
met contains "every-part" if facts["has-every-part"] == true

# (c) the garden approved it, by a vote at a meeting or its own way of deciding
met contains "approved" if facts.approved == true

# (d) it went to MLT by the date in the garden’s financial controls
met contains "on-time" if facts["sent-by-due-date"] == true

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
#     "whole-year": "It must be true that it covers MLT’s whole fiscal year,
#       from May 1 to April 30."
#     "every-part": "It must be true that it has projected income,
#       expenses by category, the surplus or deficit,
#       and the reasons behind it."
#     approved: "The garden approves its budget before it goes to MLT."
#     "on-time": "It goes to MLT well before the new fiscal year,
#       by the date MLT set for the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

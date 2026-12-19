# METADATA
# title: "The Annual Membership Meeting"
# description: >-
#   Once a year the gardens elect Directors, hear the financial statement,
#   and do any other business, before the Board’s own annual meeting.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-annual-membership-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-annual-membership-meeting"
#     title: "The Annual Membership Meeting"
#     comments: "file://./comments.md#the-annual-membership-meeting"
#     kind: "permission"
#     topic: "meetings"
#     subject: "The Annual Membership Meeting"
#     verb: "is"
#     action: "held in time"
#     facts:
#       - id: "days-before-year-end"
#         type: "number"
#         label: "the time between the meeting and the end of the fiscal year"
#         unit: "days"
#       - id: "before-the-board"
#         type: "yes-no"
#         label: "it comes before the Board’s annual meeting"
#         negative: "it comes after the Board’s annual meeting"
#     requirements:
#       - id: "not-too-early"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-before-year-end"
#               compare: "at-most"
#               to: {number: 60}
#         reason: "The Board sets it no more than 60 days before the fiscal
#           year ends."
#       - id: "not-too-late"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-before-year-end"
#               compare: "at-least"
#               to: {number: 20}
#         reason: "The Board sets it at least 20 days before the fiscal
#           year ends."
#       - id: "first"
#         condition:
#           match: "all"
#           tests: [{fact: "before-the-board", is: true}]
#         reason: "It is held before the Board’s annual meeting."
#     standard: "meetings.fairgarden.org/policies/annual-meeting"
#     covers: "meetings"
package handbook.mlt.policies["the-annual-membership-meeting"]

import rego.v1

# METADATA
# title: "The Annual Membership Meeting"
# description: >-
#   The Annual Membership Meeting is held in time only if all of these are true:
#
#   (a) the time between the meeting and the end of the fiscal year is at most
#   60 days;
#
#   (b) the time between the meeting and the end of the fiscal year is at least
#   20 days;
#
#   (c) it comes before the Board’s annual meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "days-before-year-end"
#     - "before-the-board"
#   standard: "meetings.fairgarden.org/policies/annual-meeting"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# days-before-year-end: the time between the meeting
# and the end of the fiscal year; a number of days
# before-the-board: whether it comes before the Board’s annual meeting;
# true or false
told_fact("days-before-year-end") := input.facts["days-before-year-end"] if {
	is_number(input.facts["days-before-year-end"])
}

told_fact("before-the-board") := input.facts["before-the-board"] if is_boolean(input.facts["before-the-board"])

fact_pairs contains [id, value] if {
	some id in ["days-before-year-end", "before-the-board"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["days-before-year-end", "before-the-board"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between the meeting and the end of the fiscal year is at most
#     60 days
met contains "not-too-early" if facts["days-before-year-end"] <= 60

# (b) the time between the meeting and the end of the fiscal year is at least
#     20 days
met contains "not-too-late" if facts["days-before-year-end"] >= 20

# (c) it comes before the Board’s annual meeting
met contains "first" if facts["before-the-board"] == true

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
#     "not-too-early": "The Board sets it no more than 60 days before the fiscal
#       year ends."
#     "not-too-late": "The Board sets it at least 20 days before the fiscal
#       year ends."
#     first: "It is held before the Board’s annual meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

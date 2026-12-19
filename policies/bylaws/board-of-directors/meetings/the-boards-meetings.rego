# METADATA
# title: "The Board’s meetings"
# description: >-
#   The Board meets often enough to lead, and its annual meeting follows
#   the Members’.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-boards-meetings"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-boards-meetings"
#     title: "The Board’s meetings"
#     comments: "file://./comments.md#the-boards-meetings"
#     kind: "permission"
#     topic: "meetings"
#     subject: "The Board’s year"
#     verb: "is"
#     action: "as the bylaws ask"
#     facts:
#       - id: "regular-meetings"
#         type: "number"
#         label: "the number of regular meetings in the year, evenly spaced"
#       - id: "days-before-year-end"
#         type: "number"
#         label: "the time between its annual meeting
#           and the end of the fiscal year"
#         unit: "days"
#       - id: "after-the-members"
#         type: "yes-no"
#         label: "its annual meeting comes after the Annual Membership Meeting"
#         negative: "its annual meeting comes before the Annual
#           Membership Meeting"
#     requirements:
#       - id: "six"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "regular-meetings", compare: "at-least", to: {number: 6}}
#         reason: "The Board meets at least six times a year, evenly spaced."
#       - id: "window"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-before-year-end"
#               compare: "at-least"
#               to: {number: 30}
#             - fact: "days-before-year-end"
#               compare: "at-most"
#               to: {number: 60}
#         reason: "Its annual meeting is 30 to 60 days before the fiscal
#           year ends."
#       - id: "after"
#         condition:
#           match: "all"
#           tests: [{fact: "after-the-members", is: true}]
#         reason: "Its annual meeting comes after the Annual
#           Membership Meeting."
#     standard: "meetings.fairgarden.org/policies/board-meetings"
#     setBy: ["the-boards-meeting-schedule"]
#     covers: "leading"
package handbook.mlt.policies["the-boards-meetings"]

import rego.v1

# METADATA
# title: "The Board’s meetings"
# description: "The Board’s year is as the bylaws ask only
#   if all of these are true:\n(a) the number of regular meetings in the year,
#   evenly spaced is at least 6;\n(b) all of these are true:\n      (i) the time
#   between its annual meeting and the end of the fiscal year is at least 30
#   days;\n      (ii) the time between its annual meeting
#   and the end of the fiscal year is at most 60 days;\n(c) its annual meeting
#   comes after the Annual Membership Meeting."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "regular-meetings"
#     - "days-before-year-end"
#     - "after-the-members"
#   standard: "meetings.fairgarden.org/policies/board-meetings"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# regular-meetings: the number of regular meetings in the year, evenly spaced;
# a number
# days-before-year-end: the time between its annual meeting
# and the end of the fiscal year; a number of days
# after-the-members: whether its annual meeting comes after the Annual
# Membership Meeting; true or false
told_fact("regular-meetings") := input.facts["regular-meetings"] if is_number(input.facts["regular-meetings"])

told_fact("days-before-year-end") := input.facts["days-before-year-end"] if {
	is_number(input.facts["days-before-year-end"])
}

told_fact("after-the-members") := input.facts["after-the-members"] if is_boolean(input.facts["after-the-members"])

fact_pairs contains [id, value] if {
	some id in ["regular-meetings", "days-before-year-end", "after-the-members"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["regular-meetings", "days-before-year-end", "after-the-members"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of regular meetings in the year, evenly spaced is at least 6
met contains "six" if facts["regular-meetings"] >= 6

# (b) all of these are true:
#       (i) the time between its annual meeting and the end of the fiscal year
#           is at least 30 days;
#       (ii) the time between its annual meeting and the end of the fiscal year
#            is at most 60 days
met contains "window" if {
	facts["days-before-year-end"] >= 30
	facts["days-before-year-end"] <= 60
}

# (c) its annual meeting comes after the Annual Membership Meeting
met contains "after" if facts["after-the-members"] == true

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
#     six: "The Board meets at least six times a year, evenly spaced."
#     window: "Its annual meeting is 30 to 60 days before the fiscal year ends."
#     after: "Its annual meeting comes after the Annual Membership Meeting."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

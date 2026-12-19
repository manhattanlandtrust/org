# METADATA
# title: "What gardens get before a meeting"
# description: >-
#   Every garden can read what it votes on, and knows who may vote,
#   before the meeting.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#what-gardens-get-before-a-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "what-gardens-get-before-a-meeting"
#     title: "What gardens get before a meeting"
#     comments: "file://./comments.md#what-gardens-get-before-a-meeting"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A meeting of the Members"
#     verb: "is"
#     action: "prepared"
#     facts:
#       - id: "business-days-ahead"
#         type: "number"
#         label: "the time between sending the draft minutes, financial reports,
#           agenda and what is to be voted on, and the meeting"
#         unit: "business days"
#       - id: "voter-list-ready"
#         type: "yes-no"
#         label: "the certified list of those who may vote is ready for
#           whoever presides"
#         negative: "there is no certified list of who may vote"
#     requirements:
#       - id: "in-time"
#         condition:
#           match: "all"
#           tests:
#             - fact: "business-days-ahead"
#               compare: "at-least"
#               to: {number: 10}
#         reason: "Everything to be reviewed or voted on goes to the gardens at
#           least ten business days ahead."
#       - id: "list"
#         condition:
#           match: "all"
#           tests: [{fact: "voter-list-ready", is: true}]
#         reason: "The Secretary certifies a list of the Representatives
#           and Alternates who may vote."
#     standard: "meetings.fairgarden.org/policies/materials"
#     covers: "deciding"
package handbook.mlt.policies["what-gardens-get-before-a-meeting"]

import rego.v1

# METADATA
# title: "What gardens get before a meeting"
# description: >-
#   A meeting of the Members is prepared only if all of these are true:
#
#   (a) the time between sending the draft minutes, financial reports,
#   agenda and what is to be voted on, and the meeting is at least 10
#   business days;
#
#   (b) the certified list of those who may vote is ready for whoever presides.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "business-days-ahead"
#     - "voter-list-ready"
#   standard: "meetings.fairgarden.org/policies/materials"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# business-days-ahead: the time between sending the draft minutes,
# financial reports, agenda and what is to be voted on, and the meeting;
# a number of business days
# voter-list-ready: whether the certified list of those
# who may vote is ready for whoever presides; true or false
told_fact("business-days-ahead") := input.facts["business-days-ahead"] if is_number(input.facts["business-days-ahead"])

told_fact("voter-list-ready") := input.facts["voter-list-ready"] if is_boolean(input.facts["voter-list-ready"])

fact_pairs contains [id, value] if {
	some id in ["business-days-ahead", "voter-list-ready"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["business-days-ahead", "voter-list-ready"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between sending the draft minutes, financial reports,
#     agenda and what is to be voted on, and the meeting is at least 10
#     business days
met contains "in-time" if facts["business-days-ahead"] >= 10

# (b) the certified list of those who may vote is ready for whoever presides
met contains "list" if facts["voter-list-ready"] == true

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
#     "in-time": "Everything to be reviewed or voted on goes to the gardens at
#       least ten business days ahead."
#     list: "The Secretary certifies a list of the Representatives
#       and Alternates who may vote."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "Notice of a meeting of the Members"
# description: >-
#   Every Member Garden that may vote hears of a meeting in time to come,
#   and knows who is standing and why a special meeting was called.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#notice-of-a-meeting-of-the-members"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "notice-of-members-meetings"
#     title: "Notice of a meeting of the Members"
#     comments: "file://./comments.md#notice-of-a-meeting-of-the-members"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A meeting of the Members"
#     action: "be held"
#     facts:
#       - id: "notice-days"
#         type: "number"
#         label: "the time between the written notice and the meeting"
#         unit: "days"
#       - id: "annual-meeting"
#         type: "yes-no"
#         label: "it is the Annual Meeting"
#         negative: "it is not the Annual Meeting"
#       - id: "nominees-listed"
#         type: "yes-no"
#         label: "the notice lists those nominated for the Board of Directors"
#         negative: "the notice does not list those nominated for the Board
#           of Directors"
#       - id: "special-meeting"
#         type: "yes-no"
#         label: "it is a special meeting"
#         negative: "it is not a special meeting"
#       - id: "purpose-stated"
#         type: "yes-no"
#         label: "the notice says why the meeting was called and who called it"
#         negative: "the notice does not say why the meeting was called or
#           who called it"
#     requirements:
#       - id: "early-enough"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "notice-days", compare: "at-least", to: {number: 10}}
#         reason: "Written notice goes to every Member Garden at least 10 days
#           before a meeting."
#       - id: "not-too-early"
#         condition:
#           match: "all"
#           tests: [{fact: "notice-days", compare: "at-most", to: {number: 50}}]
#         reason: "Written notice goes out no more than 50 days before
#           a meeting."
#       - id: "nominees"
#         condition:
#           match: "all"
#           tests: [{fact: "nominees-listed", is: true}]
#         unless: {match: "all", tests: [{fact: "annual-meeting", is: false}]}
#         reason: "Notice of the Annual Meeting lists those nominated for the
#           Board of Directors."
#       - id: "why"
#         condition: {match: "all", tests: [{fact: "purpose-stated", is: true}]}
#         unless: {match: "all", tests: [{fact: "special-meeting", is: false}]}
#         reason: "Notice of a special meeting says why it was called,
#           and by whom."
#     standard: "meetings.fairgarden.org/policies/notice"
#     covers: "meetings"
package handbook.mlt.policies["notice-of-members-meetings"]

import rego.v1

# METADATA
# title: "Notice of a meeting of the Members"
# description: >-
#   A meeting of the Members may be held only if all of these are true:
#
#   (a) the time between the written notice and the meeting is at least 10 days;
#
#   (b) the time between the written notice and the meeting is at most 50 days;
#
#   (c) the notice lists those nominated for the Board of Directors,
#   unless it is not the Annual Meeting;
#
#   (d) the notice says why the meeting was called and who called it,
#   unless it is not a special meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "notice-days"
#     - "annual-meeting"
#     - "nominees-listed"
#     - "special-meeting"
#     - "purpose-stated"
#   standard: "meetings.fairgarden.org/policies/notice"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# notice-days: the time between the written notice and the meeting;
# a number of days
# annual-meeting: whether it is the Annual Meeting; true or false
# nominees-listed: whether the notice lists those nominated for the Board of
# Directors; true or false
# special-meeting: whether it is a special meeting; true or false
# purpose-stated: whether the notice says why the meeting was called and
# who called it; true or false
told_fact("notice-days") := input.facts["notice-days"] if is_number(input.facts["notice-days"])

told_fact("annual-meeting") := input.facts["annual-meeting"] if is_boolean(input.facts["annual-meeting"])

told_fact("nominees-listed") := input.facts["nominees-listed"] if is_boolean(input.facts["nominees-listed"])

told_fact("special-meeting") := input.facts["special-meeting"] if is_boolean(input.facts["special-meeting"])

told_fact("purpose-stated") := input.facts["purpose-stated"] if is_boolean(input.facts["purpose-stated"])

fact_pairs contains [id, value] if {
	some id in ["notice-days", "annual-meeting", "nominees-listed", "special-meeting", "purpose-stated"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["notice-days", "annual-meeting", "nominees-listed", "special-meeting", "purpose-stated"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between the written notice and the meeting is at least 10 days
met contains "early-enough" if facts["notice-days"] >= 10

# (b) the time between the written notice and the meeting is at most 50 days
met contains "not-too-early" if facts["notice-days"] <= 50

# (c) the notice lists those nominated for the Board of Directors,
#     unless it is not the Annual Meeting
met contains "nominees" if facts["nominees-listed"] == true

# (d) the notice says why the meeting was called and who called it,
#     unless it is not a special meeting
met contains "why" if facts["purpose-stated"] == true

# When (c) is not asked.
waived contains "nominees" if facts["annual-meeting"] == false

# When (d) is not asked.
waived contains "why" if facts["special-meeting"] == false

# Once every fact is known, each requirement with a reason that is neither met
# nor waived stands in the way.
failing contains id if {
	count(missing) == 0
	some id, _ in reason_words
	not id in met
	not id in waived
}

# What each requirement that stands in the way says.
reasons[id] := reason_words[id] if some id in failing

# Each requirement’s reason, in words.
# METADATA
# custom:
#   reason_words:
#     "early-enough": "Written notice goes to every Member Garden at least 10
#       days before a meeting."
#     "not-too-early": "Written notice goes out no more than 50 days before
#       a meeting."
#     nominees: "Notice of the Annual Meeting lists those nominated for the
#       Board of Directors."
#     why: "Notice of a special meeting says why it was called, and by whom."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "Notice of a Board meeting"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#notice-of-a-board-meeting"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "notice-of-board-meetings"
#     title: "Notice of a Board meeting"
#     comments: "file://./comments.md#notice-of-a-board-meeting"
#     kind: "permission"
#     topic: "meetings"
#     subject: "A Board meeting"
#     action: "be held"
#     facts:
#       - id: "fixed-by-the-board"
#         type: "yes-no"
#         label: "it is a regular meeting at a time and place the Board fixed"
#         negative: "it is not a regular meeting the Board fixed"
#       - id: "regular-meeting"
#         type: "yes-no"
#         label: "it is a regular meeting"
#         negative: "it is the annual meeting or a special meeting"
#       - id: "must-be-held-sooner"
#         type: "yes-no"
#         label: "it is a special meeting on matters needing prompt action,
#           which must be held within 48 hours"
#         negative: "it is not a special meeting
#           that must be held within 48 hours"
#       - id: "notice-hours"
#         type: "number"
#         label: "the time between notice and the meeting"
#         unit: "hours"
#       - id: "agenda-sent"
#         type: "yes-no"
#         label: "an agenda of what is to be decided went with the notice"
#         negative: "no agenda went with the notice"
#       - id: "waived"
#         type: "yes-no"
#         label: "every Director waived notice, or came without objecting"
#         negative: "not every Director waived notice"
#     requirements:
#       - id: "notice"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "notice-hours", compare: "at-least", to: {number: 48}}
#         unless:
#           match: "any"
#           tests:
#             - {fact: "fixed-by-the-board", is: true}
#             - {fact: "must-be-held-sooner", is: true}
#             - {fact: "waived", is: true}
#         reason: "Directors have notice at least 48 hours ahead,
#           unless the Board fixed the meeting, it must be held sooner,
#           or they waive it."
#       - id: "agenda"
#         condition: {match: "all", tests: [{fact: "agenda-sent", is: true}]}
#         unless:
#           match: "any"
#           tests:
#             - {fact: "regular-meeting", is: true}
#             - {fact: "waived", is: true}
#         reason: "The notice of the annual meeting
#           or a special meeting comes with an agenda of what is to be decided."
#     standard: "meetings.fairgarden.org/policies/board-notice"
#     setBy: ["the-boards-meeting-schedule"]
package handbook.mlt.policies["notice-of-board-meetings"]

import rego.v1

# METADATA
# title: "Notice of a Board meeting"
# description: "A Board meeting may be held only
#   if all of these are true:\n(a) the time between notice
#   and the meeting is at least 48 hours, unless at least one of these is
#   true:\n      (i) it is a regular meeting at a time
#   and place the Board fixed;\n      (ii) it is a special meeting on matters
#   needing prompt action, which must be held within 48 hours;\n      (iii)
#   every Director waived notice, or came without objecting;\n(b) an agenda of
#   what is to be decided went with the notice, unless at least one of these is
#   true:\n      (i) it is a regular meeting;\n      (ii) every Director waived
#   notice, or came without objecting."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "meetings"
#   facts:
#     - "fixed-by-the-board"
#     - "regular-meeting"
#     - "must-be-held-sooner"
#     - "notice-hours"
#     - "agenda-sent"
#     - "waived"
#   standard: "meetings.fairgarden.org/policies/board-notice"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# fixed-by-the-board: whether it is a regular meeting at a time
# and place the Board fixed; true or false
# regular-meeting: whether it is a regular meeting; true or false
# must-be-held-sooner: whether it is a special meeting on matters needing prompt
# action, which must be held within 48 hours; true or false
# notice-hours: the time between notice and the meeting; a number of hours
# agenda-sent: whether an agenda of what is to be decided went with the notice;
# true or false
# waived: whether every Director waived notice, or came without objecting;
# true or false
told_fact("fixed-by-the-board") := input.facts["fixed-by-the-board"] if is_boolean(input.facts["fixed-by-the-board"])

told_fact("regular-meeting") := input.facts["regular-meeting"] if is_boolean(input.facts["regular-meeting"])

told_fact("must-be-held-sooner") := input.facts["must-be-held-sooner"] if is_boolean(input.facts["must-be-held-sooner"])

told_fact("notice-hours") := input.facts["notice-hours"] if is_number(input.facts["notice-hours"])

told_fact("agenda-sent") := input.facts["agenda-sent"] if is_boolean(input.facts["agenda-sent"])

told_fact("waived") := input.facts.waived if is_boolean(input.facts.waived)

fact_pairs contains [id, value] if {
	some id in ["fixed-by-the-board", "regular-meeting", "must-be-held-sooner", "notice-hours", "agenda-sent", "waived"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["fixed-by-the-board", "regular-meeting", "must-be-held-sooner", "notice-hours", "agenda-sent", "waived"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between notice and the meeting is at least 48 hours,
#     unless at least one of these is true:
#       (i) it is a regular meeting at a time and place the Board fixed;
#       (ii) it is a special meeting on matters needing prompt action,
#            which must be held within 48 hours;
#       (iii) every Director waived notice, or came without objecting
met contains "notice" if facts["notice-hours"] >= 48

# (b) an agenda of what is to be decided went with the notice,
#     unless at least one of these is true:
#       (i) it is a regular meeting;
#       (ii) every Director waived notice, or came without objecting
met contains "agenda" if facts["agenda-sent"] == true

# When (a) is not asked.
waived contains "notice" if facts["fixed-by-the-board"] == true

waived contains "notice" if facts["must-be-held-sooner"] == true

waived contains "notice" if facts.waived == true

# When (b) is not asked.
waived contains "agenda" if facts["regular-meeting"] == true

waived contains "agenda" if facts.waived == true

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
#     notice: "Directors have notice at least 48 hours ahead,
#       unless the Board fixed the meeting, it must be held sooner,
#       or they waive it."
#     agenda: "The notice of the annual meeting or a special meeting comes with
#       an agenda of what is to be decided."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

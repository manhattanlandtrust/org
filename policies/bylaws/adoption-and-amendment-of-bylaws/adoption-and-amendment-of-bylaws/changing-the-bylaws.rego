# METADATA
# title: "Changing the bylaws"
# description: >-
#   The bylaws are what every Member Garden agreed to,
#   so only the Members change them, by two-thirds,
#   after every garden has seen the change. The Board of Directors cannot amend
#   or repeal them.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#changing-the-bylaws"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "changing-the-bylaws"
#     title: "Changing the bylaws"
#     comments: "file://./comments.md#changing-the-bylaws"
#     kind: "permission"
#     topic: "amendments"
#     subject: "The members"
#     action: "change these bylaws"
#     facts:
#       - id: "change-notice"
#         type: "number"
#         label: "the time every member had the change, word for word,
#           before the meeting"
#         unit: "days"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for the motion"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast"
#         help: "Every vote given, for or against. Abstaining is not a vote."
#       - id: "quorum-present"
#         type: "yes-no"
#         label: "a quorum of the Member Gardens is present"
#         negative: "there is no quorum of the Member Gardens"
#         policy: "members-meeting-quorum"
#       - id: "quorum-votes"
#         type: "number"
#         label: "the number of Member Gardens that make a quorum"
#     requirements:
#       - id: "notice"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "change-notice", compare: "at-least", to: {number: 10}}
#         reason: "Every member has to see the change, word for word,
#           10 days before the meeting. Decide it at a later one."
#       - id: "votes"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "at-least"
#               to: {share: {numerator: 2, denominator: 3, of: "votes-cast"}}
#       - id: "at-a-quorate-meeting"
#         condition: {match: "all", tests: [{fact: "quorum-present", is: true}]}
#         reason: "Amendments are decided at a meeting of the Members with
#           a quorum."
#       - id: "votes-make-a-quorum"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "at-least"
#               to: {fact: "quorum-votes"}
#         reason: "The votes for an amendment have to be at least as many as
#           make a quorum."
#     standard: "procedure.fairgarden.org/policies/amending-the-bylaws"
#     covers: "changing-the-bylaws"
package handbook.mlt.policies["changing-the-bylaws"]

import data.handbook.mlt.policies["members-meeting-quorum"] as members_meeting_quorum
import rego.v1

# METADATA
# title: "Changing the bylaws"
# description: >-
#   The members may change these bylaws only if all of these are true:
#
#   (a) the time every member had the change, word for word,
#   before the meeting is at least 10 days;
#
#   (b) the number of votes for the motion is at least two-thirds of the
#   votes cast;
#
#   (c) a quorum of the Member Gardens is present;
#
#   (d) the number of votes for the motion is at least the number of Member
#   Gardens that make a quorum.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "amendments"
#   facts:
#     - "change-notice"
#     - "votes-for"
#     - "votes-cast"
#     - "quorum-present"
#     - "quorum-votes"
#   answered_by:
#     quorum-present: "members-meeting-quorum"
#   standard: "procedure.fairgarden.org/policies/amending-the-bylaws"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# change-notice: the time every member had the change, word for word,
# before the meeting; a number of days
# votes-for: the number of votes for the motion; a number
# votes-cast: the number of votes cast; a number
# quorum-present: whether a quorum of the Member Gardens is present;
# true or false
# quorum-votes: the number of Member Gardens that make a quorum; a number
told_fact("change-notice") := input.facts["change-notice"] if is_number(input.facts["change-notice"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

told_fact("quorum-present") := input.facts["quorum-present"] if is_boolean(input.facts["quorum-present"])

told_fact("quorum-votes") := input.facts["quorum-votes"] if is_number(input.facts["quorum-votes"])

fact_pairs contains [id, value] if {
	some id in ["change-notice", "votes-for", "votes-cast", "quorum-present", "quorum-votes"]
	value := told_fact(id)
}

# Not told: what members-meeting-quorum answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["quorum-present", members_meeting_quorum.decision.allow] if {
	not told_yes_no("quorum-present")
	count(members_meeting_quorum.decision.missing) == 0
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Whether a fact was told as true or false.
told_yes_no(id) if is_boolean(input.facts[id])

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["change-notice", "votes-for", "votes-cast", "quorum-present", "quorum-votes"]
	not id in told
]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time every member had the change, word for word,
#     before the meeting is at least 10 days
met contains "notice" if facts["change-notice"] >= 10

# (b) the number of votes for the motion is at least two-thirds of the
#     votes cast
met contains "votes" if hundredths(facts["votes-for"]) * 3 >= 2 * hundredths(facts["votes-cast"])

# (c) a quorum of the Member Gardens is present
met contains "at-a-quorate-meeting" if facts["quorum-present"] == true

# (d) the number of votes for the motion is at least the number of Member
#     Gardens that make a quorum
met contains "votes-make-a-quorum" if facts["votes-for"] >= facts["quorum-votes"]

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
#     notice: "Every member has to see the change, word for word,
#       10 days before the meeting. Decide it at a later one."
#     votes: "The number of votes for the motion must be at least two-thirds of
#       the votes cast."
#     "at-a-quorate-meeting": "Amendments are decided at a meeting of the
#       Members with a quorum."
#     "votes-make-a-quorum": "The votes for an amendment have to be at least as
#       many as make a quorum."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"changing-the-bylaws": {
		"says": "Change these bylaws",
		"outcome": "membership",
		"label": "the members",
		"authority": "membership",
	},
}

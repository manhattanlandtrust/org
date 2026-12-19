# METADATA
# title: "Passing an action that takes two-thirds"
# description: >-
#   An amendment, a merger, a dissolution, or giving up nearly everything MLT
#   has, passes only with a large share of the gardens behind it,
#   and never with a handful at a thin meeting.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#passing-an-action-that-takes-two-thirds"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "passing-a-two-thirds-action"
#     title: "Passing an action that takes two-thirds"
#     comments: "file://./comments.md#passing-an-action-that-takes-two-thirds"
#     kind: "permission"
#     topic: "voting"
#     subject: "An action that takes two-thirds of the Members"
#     action: "pass"
#     facts:
#       - id: "quorum-present"
#         type: "yes-no"
#         label: "a quorum of the Member Gardens is present"
#         negative: "there is no quorum of the Member Gardens"
#         policy: "members-meeting-quorum"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of votes for it"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast, blank votes
#           and abstentions left out"
#       - id: "quorum-votes"
#         type: "number"
#         label: "the number of Member Gardens that make a quorum"
#     requirements:
#       - id: "quorum"
#         condition: {match: "all", tests: [{fact: "quorum-present", is: true}]}
#         reason: "It is decided at a meeting of the Members with a quorum."
#       - id: "two-thirds"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "at-least"
#               to: {share: {numerator: 2, denominator: 3, of: "votes-cast"}}
#         reason: "It takes two-thirds of the votes cast."
#       - id: "enough-votes"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "at-least"
#               to: {fact: "quorum-votes"}
#         reason: "The votes for it have to be at least as many as make
#           a quorum."
#     standard: "meetings.fairgarden.org/policies/supermajority"
#     covers: "deciding"
package handbook.mlt.policies["passing-a-two-thirds-action"]

import data.handbook.mlt.policies["members-meeting-quorum"] as members_meeting_quorum
import rego.v1

# METADATA
# title: "Passing an action that takes two-thirds"
# description: >-
#   An action that takes two-thirds of the Members may pass only
#   if all of these are true:
#
#   (a) a quorum of the Member Gardens is present;
#
#   (b) the number of votes for it is at least two-thirds of the votes cast,
#   blank votes and abstentions left out;
#
#   (c) the number of votes for it is at least the number of Member Gardens
#   that make a quorum.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "quorum-present"
#     - "votes-for"
#     - "votes-cast"
#     - "quorum-votes"
#   answered_by:
#     quorum-present: "members-meeting-quorum"
#   standard: "meetings.fairgarden.org/policies/supermajority"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# quorum-present: whether a quorum of the Member Gardens is present;
# true or false
# votes-for: the number of votes for it; a number
# votes-cast: the number of votes cast, blank votes and abstentions left out;
# a number
# quorum-votes: the number of Member Gardens that make a quorum; a number
told_fact("quorum-present") := input.facts["quorum-present"] if is_boolean(input.facts["quorum-present"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

told_fact("quorum-votes") := input.facts["quorum-votes"] if is_number(input.facts["quorum-votes"])

fact_pairs contains [id, value] if {
	some id in ["quorum-present", "votes-for", "votes-cast", "quorum-votes"]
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
missing := [id | some id in ["quorum-present", "votes-for", "votes-cast", "quorum-votes"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) a quorum of the Member Gardens is present
met contains "quorum" if facts["quorum-present"] == true

# (b) the number of votes for it is at least two-thirds of the votes cast,
#     blank votes and abstentions left out
met contains "two-thirds" if hundredths(facts["votes-for"]) * 3 >= 2 * hundredths(facts["votes-cast"])

# (c) the number of votes for it is at least the number of Member Gardens
#     that make a quorum
met contains "enough-votes" if facts["votes-for"] >= facts["quorum-votes"]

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
#     quorum: "It is decided at a meeting of the Members with a quorum."
#     "two-thirds": "It takes two-thirds of the votes cast."
#     "enough-votes": "The votes for it have to be at least as many as make
#       a quorum."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

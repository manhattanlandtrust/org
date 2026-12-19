# METADATA
# title: "Electing a Director"
# description: >-
#   Directors are chosen by the gardens, in secret,
#   from a slate the Nominations Committee prepares.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#electing-a-director"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "electing-a-director"
#     title: "Electing a Director"
#     comments: "file://./comments.md#electing-a-director"
#     kind: "permission"
#     topic: "officers"
#     subject: "A candidate"
#     verb: "is"
#     action: "elected a Director"
#     facts:
#       - id: "candidate-may-serve"
#         type: "yes-no"
#         label: "the candidate may be a Director"
#         negative: "the candidate may not be a Director"
#         policy: "who-may-be-a-director"
#       - id: "nominated"
#         type: "yes-no"
#         label: "the Nominations Committee nominated the candidate"
#         negative: "the Nominations Committee did not nominate the candidate"
#       - id: "quorum-present"
#         type: "yes-no"
#         label: "a quorum of the Member Gardens is present"
#         negative: "there is no quorum of the Member Gardens"
#         policy: "members-meeting-quorum"
#       - id: "secret-ballot"
#         type: "yes-no"
#         label: "the vote was by secret written ballot"
#         negative: "the vote was not by secret written ballot"
#       - id: "candidate-votes"
#         type: "number"
#         label: "the number of votes for the candidate"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast"
#     requirements:
#       - id: "may-serve"
#         condition:
#           match: "all"
#           tests: [{fact: "candidate-may-serve", is: true}]
#       - id: "nominated"
#         condition: {match: "all", tests: [{fact: "nominated", is: true}]}
#         reason: "A Director is nominated by the Nominations Committee."
#       - id: "quorum"
#         condition: {match: "all", tests: [{fact: "quorum-present", is: true}]}
#         reason: "Directors are elected at the Annual Membership Meeting,
#           with a quorum present."
#       - id: "secret"
#         condition: {match: "all", tests: [{fact: "secret-ballot", is: true}]}
#         reason: "Directors are elected by secret written ballot."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "candidate-votes"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "votes-cast"}}
#         reason: "A Director is elected by a majority of the votes cast."
#     standard: "meetings.fairgarden.org/policies/elections"
#     covers: "electing"
package handbook.mlt.policies["electing-a-director"]

import data.handbook.mlt.policies["members-meeting-quorum"] as members_meeting_quorum
import data.handbook.mlt.policies["who-may-be-a-director"] as who_may_be_a_director
import rego.v1

# METADATA
# title: "Electing a Director"
# description: >-
#   A candidate is elected a Director only if all of these are true:
#
#   (a) the candidate may be a Director;
#
#   (b) the Nominations Committee nominated the candidate;
#
#   (c) a quorum of the Member Gardens is present;
#
#   (d) the vote was by secret written ballot;
#
#   (e) the number of votes for the candidate is more than 50% of the
#   votes cast.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "candidate-may-serve"
#     - "nominated"
#     - "quorum-present"
#     - "secret-ballot"
#     - "candidate-votes"
#     - "votes-cast"
#   answered_by:
#     candidate-may-serve: "who-may-be-a-director"
#     quorum-present: "members-meeting-quorum"
#   standard: "meetings.fairgarden.org/policies/elections"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# candidate-may-serve: whether the candidate may be a Director; true or false
# nominated: whether the Nominations Committee nominated the candidate;
# true or false
# quorum-present: whether a quorum of the Member Gardens is present;
# true or false
# secret-ballot: whether the vote was by secret written ballot; true or false
# candidate-votes: the number of votes for the candidate; a number
# votes-cast: the number of votes cast; a number
told_fact("candidate-may-serve") := input.facts["candidate-may-serve"] if is_boolean(input.facts["candidate-may-serve"])

told_fact("nominated") := input.facts.nominated if is_boolean(input.facts.nominated)

told_fact("quorum-present") := input.facts["quorum-present"] if is_boolean(input.facts["quorum-present"])

told_fact("secret-ballot") := input.facts["secret-ballot"] if is_boolean(input.facts["secret-ballot"])

told_fact("candidate-votes") := input.facts["candidate-votes"] if is_number(input.facts["candidate-votes"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

fact_pairs contains [id, value] if {
	some id in ["candidate-may-serve", "nominated", "quorum-present", "secret-ballot", "candidate-votes", "votes-cast"]
	value := told_fact(id)
}

# Not told: what who-may-be-a-director answers, asked with the same facts,
# when it has every one it needs.
fact_pairs contains ["candidate-may-serve", who_may_be_a_director.decision.allow] if {
	not told_yes_no("candidate-may-serve")
	count(who_may_be_a_director.decision.missing) == 0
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
	some id in ["candidate-may-serve", "nominated", "quorum-present", "secret-ballot", "candidate-votes", "votes-cast"]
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

# (a) the candidate may be a Director
met contains "may-serve" if facts["candidate-may-serve"] == true

# (b) the Nominations Committee nominated the candidate
met contains "nominated" if facts.nominated == true

# (c) a quorum of the Member Gardens is present
met contains "quorum" if facts["quorum-present"] == true

# (d) the vote was by secret written ballot
met contains "secret" if facts["secret-ballot"] == true

# (e) the number of votes for the candidate is more than 50% of the votes cast
met contains "majority" if hundredths(facts["candidate-votes"]) * 2 > 1 * hundredths(facts["votes-cast"])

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
#     "may-serve": "It must be true that the candidate may be a Director."
#     nominated: "A Director is nominated by the Nominations Committee."
#     quorum: "Directors are elected at the Annual Membership Meeting,
#       with a quorum present."
#     secret: "Directors are elected by secret written ballot."
#     majority: "A Director is elected by a majority of the votes cast."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

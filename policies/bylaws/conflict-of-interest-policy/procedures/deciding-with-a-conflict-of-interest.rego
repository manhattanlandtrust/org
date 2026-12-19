# METADATA
# title: "Deciding with a conflict of interest"
# description: >-
#   MLT enters an arrangement someone could gain from only
#   when those with nothing to gain decide it is fair, and in MLT’s interest.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#deciding-with-a-conflict-of-interest"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "deciding-with-a-conflict-of-interest"
#     title: "Deciding with a conflict of interest"
#     comments: "file://./comments.md#deciding-with-a-conflict-of-interest"
#     kind: "permission"
#     topic: "conduct"
#     subject: "MLT"
#     action: "enter a transaction in which someone has a conflict of interest"
#     facts:
#       - id: "disclosed"
#         type: "yes-no"
#         label: "the interested person disclosed the interest and the facts"
#         negative: "the interest was not disclosed"
#       - id: "left-the-room"
#         type: "yes-no"
#         label: "they left for the discussion and the vote"
#         negative: "they stayed for the discussion or the vote"
#       - id: "disinterested-votes-for"
#         type: "number"
#         label: "the number of disinterested Directors voting for it"
#       - id: "disinterested-present"
#         type: "number"
#         label: "the number of disinterested Directors present"
#     requirements:
#       - id: "disclose"
#         condition: {match: "all", tests: [{fact: "disclosed", is: true}]}
#         reason: "The interested person discloses the interest, and the facts."
#       - id: "leave"
#         condition: {match: "all", tests: [{fact: "left-the-room", is: true}]}
#         reason: "They leave for the discussion and the vote."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "disinterested-votes-for"
#               compare: "more-than"
#               to:
#                 share:
#                   numerator: 1
#                   denominator: 2
#                   of: "disinterested-present"
#         reason: "A majority of the disinterested Directors decides it is fair,
#           and in MLT’s interest."
#     standard: "procedure.fairgarden.org/policies/conflicts-of-interest"
#     covers: "conflicts-of-interest"
package handbook.mlt.policies["deciding-with-a-conflict-of-interest"]

import rego.v1

# METADATA
# title: "Deciding with a conflict of interest"
# description: >-
#   MLT may enter a transaction in which someone has a conflict of interest only
#   if all of these are true:
#
#   (a) the interested person disclosed the interest and the facts;
#
#   (b) they left for the discussion and the vote;
#
#   (c) the number of disinterested Directors voting for it is more than 50% of
#   the disinterested Directors present.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "disclosed"
#     - "left-the-room"
#     - "disinterested-votes-for"
#     - "disinterested-present"
#   standard: "procedure.fairgarden.org/policies/conflicts-of-interest"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# disclosed: whether the interested person disclosed the interest and the facts;
# true or false
# left-the-room: whether they left for the discussion and the vote;
# true or false
# disinterested-votes-for: the number of disinterested Directors voting for it;
# a number
# disinterested-present: the number of disinterested Directors present; a number
told_fact("disclosed") := input.facts.disclosed if is_boolean(input.facts.disclosed)

told_fact("left-the-room") := input.facts["left-the-room"] if is_boolean(input.facts["left-the-room"])

told_fact("disinterested-votes-for") := input.facts["disinterested-votes-for"] if {
	is_number(input.facts["disinterested-votes-for"])
}

told_fact("disinterested-present") := input.facts["disinterested-present"] if {
	is_number(input.facts["disinterested-present"])
}

fact_pairs contains [id, value] if {
	some id in ["disclosed", "left-the-room", "disinterested-votes-for", "disinterested-present"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["disclosed", "left-the-room", "disinterested-votes-for", "disinterested-present"]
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

# (a) the interested person disclosed the interest and the facts
met contains "disclose" if facts.disclosed == true

# (b) they left for the discussion and the vote
met contains "leave" if facts["left-the-room"] == true

# (c) the number of disinterested Directors voting for it is more than 50% of
#     the disinterested Directors present
met contains "majority" if {
	hundredths(facts["disinterested-votes-for"]) * 2 > 1 * hundredths(facts["disinterested-present"])
}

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
#     disclose: "The interested person discloses the interest, and the facts."
#     leave: "They leave for the discussion and the vote."
#     majority: "A majority of the disinterested Directors decides it is fair,
#       and in MLT’s interest."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

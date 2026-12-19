# METADATA
# title: "Deciding at a meeting of the Board"
# description: >-
#   The Board decides with most of its Directors there;
#   giving up all or nearly all of what MLT has takes two-thirds of the
#   whole Board.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#deciding-at-a-meeting-of-the-board"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "deciding-at-a-board-meeting"
#     title: "Deciding at a meeting of the Board"
#     comments: "file://./comments.md#deciding-at-a-meeting-of-the-board"
#     kind: "permission"
#     topic: "voting"
#     subject: "The Board of Directors"
#     action: "act at a meeting"
#     facts:
#       - id: "present"
#         type: "number"
#         label: "the number of Directors present"
#       - id: "entire-body"
#         type: "number"
#         label: "the number of Directors on the entire Board"
#       - id: "votes-for"
#         type: "number"
#         label: "the number of Directors voting for it"
#       - id: "all-assets"
#         type: "yes-no"
#         label: "it buys, sells, mortgages, leases or disposes of all
#           or nearly all of MLT’s property or assets"
#         negative: "it does not concern all or nearly all of MLT’s property
#           or assets"
#     requirements:
#       - id: "quorum"
#         condition:
#           match: "all"
#           tests:
#             - fact: "present"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "entire-body"}}
#         reason: "A majority of the entire Board make a quorum.
#           Those present can only adjourn until there is one."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "present"}}
#         reason: "It takes a majority of the Directors present."
#       - id: "two-thirds"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "at-least"
#               to: {share: {numerator: 2, denominator: 3, of: "entire-body"}}
#         unless: {match: "all", tests: [{fact: "all-assets", is: false}]}
#         reason: "For all or nearly all of MLT’s property or assets,
#           it takes two-thirds of the entire Board."
#     standard: "meetings.fairgarden.org/policies/board-decisions"
#     covers: "leading"
package handbook.mlt.policies["deciding-at-a-board-meeting"]

import rego.v1

# METADATA
# title: "Deciding at a meeting of the Board"
# description: >-
#   The Board of Directors may act at a meeting only if all of these are true:
#
#   (a) the number of Directors present is more than 50% of the Directors on the
#   entire Board;
#
#   (b) the number of Directors voting for it is more than 50% of the
#   Directors present;
#
#   (c) the number of Directors voting for it is at least two-thirds of the
#   Directors on the entire Board, unless it does not concern all
#   or nearly all of MLT’s property or assets.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "voting"
#   facts:
#     - "present"
#     - "entire-body"
#     - "votes-for"
#     - "all-assets"
#   standard: "meetings.fairgarden.org/policies/board-decisions"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# present: the number of Directors present; a number
# entire-body: the number of Directors on the entire Board; a number
# votes-for: the number of Directors voting for it; a number
# all-assets: whether it buys, sells, mortgages, leases or disposes of all
# or nearly all of MLT’s property or assets; true or false
told_fact("present") := input.facts.present if is_number(input.facts.present)

told_fact("entire-body") := input.facts["entire-body"] if is_number(input.facts["entire-body"])

told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("all-assets") := input.facts["all-assets"] if is_boolean(input.facts["all-assets"])

fact_pairs contains [id, value] if {
	some id in ["present", "entire-body", "votes-for", "all-assets"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["present", "entire-body", "votes-for", "all-assets"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Directors present is more than 50% of the Directors on the
#     entire Board
met contains "quorum" if hundredths(facts.present) * 2 > 1 * hundredths(facts["entire-body"])

# (b) the number of Directors voting for it is more than 50% of the
#     Directors present
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts.present)

# (c) the number of Directors voting for it is at least two-thirds of the
#     Directors on the entire Board, unless it does not concern all
#     or nearly all of MLT’s property or assets
met contains "two-thirds" if hundredths(facts["votes-for"]) * 3 >= 2 * hundredths(facts["entire-body"])

# When (c) is not asked.
waived contains "two-thirds" if facts["all-assets"] == false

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
#     quorum: "A majority of the entire Board make a quorum.
#       Those present can only adjourn until there is one."
#     majority: "It takes a majority of the Directors present."
#     "two-thirds": "For all or nearly all of MLT’s property or assets,
#       it takes two-thirds of the entire Board."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"deciding-at-a-board-meeting": {
		"says": "Act at a meeting",
		"outcome": "board",
		"label": "the Board of Directors",
		"authority": "board",
	},
}

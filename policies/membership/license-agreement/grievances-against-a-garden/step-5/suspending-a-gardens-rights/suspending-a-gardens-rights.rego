# METADATA
# title: "Suspending a garden’s rights"
# description: >-
#   A garden that does not improve on probation can lose its vote,
#   and MLT’s help, but only after it is heard.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#suspending-a-gardens-rights"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "suspending-a-gardens-rights"
#     title: "Suspending a garden’s rights"
#     comments: "file://./comments.md#suspending-a-gardens-rights"
#     kind: "permission"
#     topic: "grievances"
#     subject: "The Board"
#     action: "suspend a garden group’s membership rights,
#       financial help or support"
#     facts:
#       - id: "on-probation"
#         type: "yes-no"
#         label: "the Board put the group on probation"
#         negative: "the group is not on probation"
#       - id: "weeks-on-probation"
#         type: "number"
#         label: "the number of weeks since probation began,
#           without improvement"
#       - id: "members-written-to"
#         type: "yes-no"
#         label: "every member of the group had a letter with the date,
#           time and place of the Board meeting that votes"
#         negative: "not every member of the group was written to"
#       - id: "heard"
#         type: "yes-no"
#         label: "the group could answer for itself at the Board meeting"
#         negative: "the group was not heard"
#     requirements:
#       - id: "probation"
#         condition: {match: "all", tests: [{fact: "on-probation", is: true}]}
#         reason: "Only a group on probation."
#       - id: "two-weeks"
#         condition:
#           match: "all"
#           tests:
#             - fact: "weeks-on-probation"
#               compare: "at-least"
#               to: {number: 2}
#         reason: "The group has two weeks on probation to improve."
#       - id: "written"
#         condition:
#           match: "all"
#           tests: [{fact: "members-written-to", is: true}]
#         reason: "The Board writes to every member of the group with the date,
#           time and place of the vote."
#       - id: "heard"
#         condition: {match: "all", tests: [{fact: "heard", is: true}]}
#         reason: "The group is heard before the Board votes."
#     standard: "membership.fairgarden.org/policies/sanctions"
#     bindsFollowers: true
package handbook.mlt.policies["suspending-a-gardens-rights"]

import rego.v1

# METADATA
# title: "Suspending a garden’s rights"
# description: >-
#   The Board may suspend a garden group’s membership rights,
#   financial help or support only if all of these are true:
#
#   (a) the Board put the group on probation;
#
#   (b) the number of weeks since probation began,
#   without improvement is at least 2;
#
#   (c) every member of the group had a letter with the date,
#   time and place of the Board meeting that votes;
#
#   (d) the group could answer for itself at the Board meeting.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "on-probation"
#     - "weeks-on-probation"
#     - "members-written-to"
#     - "heard"
#   standard: "membership.fairgarden.org/policies/sanctions"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "membership.fairgarden.org/policies/sanctions"
#       - "suspending-a-gardens-rights"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# on-probation: whether the Board put the group on probation; true or false
# weeks-on-probation: the number of weeks since probation began,
# without improvement; a number
# members-written-to: whether every member of the group had a letter with the
# date, time and place of the Board meeting that votes; true or false
# heard: whether the group could answer for itself at the Board meeting;
# true or false
told_fact("on-probation") := input.facts["on-probation"] if is_boolean(input.facts["on-probation"])

told_fact("weeks-on-probation") := input.facts["weeks-on-probation"] if is_number(input.facts["weeks-on-probation"])

told_fact("members-written-to") := input.facts["members-written-to"] if is_boolean(input.facts["members-written-to"])

told_fact("heard") := input.facts.heard if is_boolean(input.facts.heard)

fact_pairs contains [id, value] if {
	some id in ["on-probation", "weeks-on-probation", "members-written-to", "heard"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["on-probation", "weeks-on-probation", "members-written-to", "heard"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Board put the group on probation
met contains "probation" if facts["on-probation"] == true

# (b) the number of weeks since probation began, without improvement is at
#     least 2
met contains "two-weeks" if facts["weeks-on-probation"] >= 2

# (c) every member of the group had a letter with the date,
#     time and place of the Board meeting that votes
met contains "written" if facts["members-written-to"] == true

# (d) the group could answer for itself at the Board meeting
met contains "heard" if facts.heard == true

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
#     probation: "Only a group on probation."
#     "two-weeks": "The group has two weeks on probation to improve."
#     written: "The Board writes to every member of the group with the date,
#       time and place of the vote."
#     heard: "The group is heard before the Board votes."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"suspending-a-gardens-rights": {
		"says": "Suspend a garden group’s membership rights, financial help or support",
		"outcome": "board",
		"label": "the Board",
		"authority": "board",
	},
}

# METADATA
# title: "The Members removing a Director"
# description: >-
#   The gardens that elect the Board can remove any Director,
#   with or without cause, once everyone knows why.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-members-removing-a-director"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-members-removing-a-director"
#     title: "The Members removing a Director"
#     comments: "file://./comments.md#the-members-removing-a-director"
#     kind: "permission"
#     topic: "officers"
#     subject: "The Members"
#     action: "remove a Director"
#     facts:
#       - id: "votes-for"
#         type: "number"
#         label: "the number of Member Gardens voting to remove"
#       - id: "all-members"
#         type: "number"
#         label: "the number of Member Gardens"
#       - id: "notice-given"
#         type: "yes-no"
#         label: "every Member and Director had written notice of the
#           reasons first"
#         negative: "not everyone had written notice of the reasons"
#     requirements:
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-for"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "all-members"}}
#         reason: "It takes a majority of the entire Membership Body."
#       - id: "notice"
#         condition: {match: "all", tests: [{fact: "notice-given", is: true}]}
#         reason: "Every Member and Director has written notice of the
#           reasons first."
#     standard: "membership.fairgarden.org/policies/removal-by-members"
package handbook.mlt.policies["the-members-removing-a-director"]

import rego.v1

# METADATA
# title: "The Members removing a Director"
# description: >-
#   The Members may remove a Director only if all of these are true:
#
#   (a) the number of Member Gardens voting to remove is more than 50% of the
#   Member Gardens;
#
#   (b) every Member and Director had written notice of the reasons first.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "votes-for"
#     - "all-members"
#     - "notice-given"
#   standard: "membership.fairgarden.org/policies/removal-by-members"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# votes-for: the number of Member Gardens voting to remove; a number
# all-members: the number of Member Gardens; a number
# notice-given: whether every Member and Director had written notice of the
# reasons first; true or false
told_fact("votes-for") := input.facts["votes-for"] if is_number(input.facts["votes-for"])

told_fact("all-members") := input.facts["all-members"] if is_number(input.facts["all-members"])

told_fact("notice-given") := input.facts["notice-given"] if is_boolean(input.facts["notice-given"])

fact_pairs contains [id, value] if {
	some id in ["votes-for", "all-members", "notice-given"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["votes-for", "all-members", "notice-given"]; not id in told]

# A number in hundredths, as a whole number, so that a share of it is
# compared exactly.
hundredths(x) := round(x * 100)

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of Member Gardens voting to remove is more than 50% of the
#     Member Gardens
met contains "majority" if hundredths(facts["votes-for"]) * 2 > 1 * hundredths(facts["all-members"])

# (b) every Member and Director had written notice of the reasons first
met contains "notice" if facts["notice-given"] == true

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
#     majority: "It takes a majority of the entire Membership Body."
#     notice: "Every Member and Director has written notice of the
#       reasons first."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# Whose the task it makes somebody’s is:
# see org.fairgarden.authorities.policies.responsibilities.
responsibilities := {
	"the-members-removing-a-director": {
		"says": "Remove a Director",
		"outcome": "membership",
		"label": "the Members",
		"authority": "membership",
	},
}

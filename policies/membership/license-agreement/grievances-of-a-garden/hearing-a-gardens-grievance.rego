# METADATA
# title: "Hearing a garden’s grievance"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#hearing-a-gardens-grievance"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "hearing-a-gardens-grievance"
#     title: "Hearing a garden’s grievance"
#     comments: "file://./comments.md#hearing-a-gardens-grievance"
#     kind: "permission"
#     topic: "grievances"
#     subject: "A garden group’s grievance against MLT"
#     action: "be heard by the Board or the Members"
#     facts:
#       - id: "brought-to-committee"
#         type: "yes-no"
#         label: "it went first to the Garden Operations
#           and Maintenance Committee"
#         negative: "it skipped the committee"
#       - id: "president-told"
#         type: "yes-no"
#         label: "the committee’s chair told the President"
#         negative: "the President was not told"
#       - id: "president-referred"
#         type: "yes-no"
#         label: "the President could not resolve it,
#           and brought it to the Board or the Members"
#         negative: "the President has not brought it to the Board
#           or the Members"
#       - id: "votes-to-hear"
#         type: "number"
#         label: "the number voting to hear it"
#       - id: "votes-cast"
#         type: "number"
#         label: "the number of votes cast"
#     requirements:
#       - id: "committee"
#         condition:
#           match: "all"
#           tests: [{fact: "brought-to-committee", is: true}]
#         reason: "A grievance goes to the Garden Operations
#           and Maintenance Committee first."
#       - id: "president"
#         condition: {match: "all", tests: [{fact: "president-told", is: true}]}
#         reason: "The committee’s chair tells the President."
#       - id: "referred"
#         condition:
#           match: "all"
#           tests: [{fact: "president-referred", is: true}]
#         reason: "The President tries to resolve it first,
#           and brings it to the Board or the Members only if that fails."
#       - id: "majority"
#         condition:
#           match: "all"
#           tests:
#             - fact: "votes-to-hear"
#               compare: "more-than"
#               to: {share: {numerator: 1, denominator: 2, of: "votes-cast"}}
#         reason: "A majority decides to hear it."
#     standard: "membership.fairgarden.org/policies/grievances"
#     bindsFollowers: true
package handbook.mlt.policies["hearing-a-gardens-grievance"]

import rego.v1

# METADATA
# title: "Hearing a garden’s grievance"
# description: >-
#   A garden group’s grievance against MLT may be heard by the Board
#   or the Members only if all of these are true:
#
#   (a) it went first to the Garden Operations and Maintenance Committee;
#
#   (b) the committee’s chair told the President;
#
#   (c) the President could not resolve it, and brought it to the Board
#   or the Members;
#
#   (d) the number voting to hear it is more than 50% of the votes cast.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "brought-to-committee"
#     - "president-told"
#     - "president-referred"
#     - "votes-to-hear"
#     - "votes-cast"
#   standard: "membership.fairgarden.org/policies/grievances"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "membership.fairgarden.org/policies/grievances"
#       - "hearing-a-gardens-grievance"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# brought-to-committee: whether it went first to the Garden Operations
# and Maintenance Committee; true or false
# president-told: whether the committee’s chair told the President;
# true or false
# president-referred: whether the President could not resolve it,
# and brought it to the Board or the Members; true or false
# votes-to-hear: the number voting to hear it; a number
# votes-cast: the number of votes cast; a number
told_fact("brought-to-committee") := input.facts["brought-to-committee"] if {
	is_boolean(input.facts["brought-to-committee"])
}

told_fact("president-told") := input.facts["president-told"] if is_boolean(input.facts["president-told"])

told_fact("president-referred") := input.facts["president-referred"] if is_boolean(input.facts["president-referred"])

told_fact("votes-to-hear") := input.facts["votes-to-hear"] if is_number(input.facts["votes-to-hear"])

told_fact("votes-cast") := input.facts["votes-cast"] if is_number(input.facts["votes-cast"])

fact_pairs contains [id, value] if {
	some id in ["brought-to-committee", "president-told", "president-referred", "votes-to-hear", "votes-cast"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["brought-to-committee", "president-told", "president-referred", "votes-to-hear", "votes-cast"]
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

# (a) it went first to the Garden Operations and Maintenance Committee
met contains "committee" if facts["brought-to-committee"] == true

# (b) the committee’s chair told the President
met contains "president" if facts["president-told"] == true

# (c) the President could not resolve it, and brought it to the Board
#     or the Members
met contains "referred" if facts["president-referred"] == true

# (d) the number voting to hear it is more than 50% of the votes cast
met contains "majority" if hundredths(facts["votes-to-hear"]) * 2 > 1 * hundredths(facts["votes-cast"])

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
#     committee: "A grievance goes to the Garden Operations
#       and Maintenance Committee first."
#     president: "The committee’s chair tells the President."
#     referred: "The President tries to resolve it first,
#       and brings it to the Board or the Members only if that fails."
#     majority: "A majority decides to hear it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

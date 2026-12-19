# METADATA
# title: "Donations by check"
# description: >-
#   A donation to a sponsored garden is a donation to MLT,
#   which receives it for the garden.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#donations-by-check"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "donations-by-check"
#     title: "Donations by check"
#     comments: "file://./comments.md#donations-by-check"
#     kind: "permission"
#     topic: "money"
#     subject: "A check donated for a garden"
#     verb: "is"
#     action: "made out right"
#     facts:
#       - id: "payable-to-sponsor"
#         type: "yes-no"
#         label: "it is made payable to The Manhattan Land Trust"
#         negative: "it is made payable to someone else"
#       - id: "notes-the-member"
#         type: "yes-no"
#         label: "it has a note that it is for the garden"
#         negative: "it has no note of the garden"
#     requirements:
#       - id: "to-mlt"
#         condition:
#           match: "all"
#           tests: [{fact: "payable-to-sponsor", is: true}]
#         reason: "Checks are made payable to The Manhattan Land Trust."
#       - id: "for-the-garden"
#         condition:
#           match: "all"
#           tests: [{fact: "notes-the-member", is: true}]
#         reason: "Add a note that it is for the garden."
#     standard: "donations.fairgarden.org/policies/checks"
#     bindsFollowers: true
package handbook.mlt.policies["donations-by-check"]

import rego.v1

# METADATA
# title: "Donations by check"
# description: >-
#   A check donated for a garden is made out right only
#   if all of these are true:
#
#   (a) it is made payable to The Manhattan Land Trust;
#
#   (b) it has a note that it is for the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "payable-to-sponsor"
#     - "notes-the-member"
#   standard: "donations.fairgarden.org/policies/checks"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "donations.fairgarden.org/policies/checks"
#       - "donations-by-check"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# payable-to-sponsor: whether it is made payable to The Manhattan Land Trust;
# true or false
# notes-the-member: whether it has a note that it is for the garden;
# true or false
told_fact("payable-to-sponsor") := input.facts["payable-to-sponsor"] if is_boolean(input.facts["payable-to-sponsor"])

told_fact("notes-the-member") := input.facts["notes-the-member"] if is_boolean(input.facts["notes-the-member"])

fact_pairs contains [id, value] if {
	some id in ["payable-to-sponsor", "notes-the-member"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["payable-to-sponsor", "notes-the-member"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is made payable to The Manhattan Land Trust
met contains "to-mlt" if facts["payable-to-sponsor"] == true

# (b) it has a note that it is for the garden
met contains "for-the-garden" if facts["notes-the-member"] == true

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
#     "to-mlt": "Checks are made payable to The Manhattan Land Trust."
#     "for-the-garden": "Add a note that it is for the garden."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

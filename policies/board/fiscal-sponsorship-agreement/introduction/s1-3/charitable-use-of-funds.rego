# METADATA
# title: "Using donations for charitable purposes"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#using-donations-for-charitable-purposes"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "charitable-use-of-funds"
#     title: "Using donations for charitable purposes"
#     comments: "file://./comments.md#using-donations-for-charitable-purposes"
#     kind: "permission"
#     topic: "money"
#     subject: "A use of donated funds"
#     verb: "is"
#     action: "charitable"
#     facts:
#       - id: "charitable-purpose"
#         type: "yes-no"
#         label: "it is for a charitable purpose"
#         negative: "it is not for a charitable purpose"
#       - id: "within-mission"
#         type: "yes-no"
#         label: "it is in line with MLT’s mission"
#         negative: "it is outside MLT’s mission"
#     requirements:
#       - id: "charitable"
#         condition:
#           match: "all"
#           tests: [{fact: "charitable-purpose", is: true}]
#         reason: "All funds are used for charitable purposes."
#       - id: "mission"
#         condition: {match: "all", tests: [{fact: "within-mission", is: true}]}
#         reason: "In line with MLT’s mission."
#     bindsFollowers: true
package handbook.mlt.policies["charitable-use-of-funds"]

import rego.v1

# METADATA
# title: "Using donations for charitable purposes"
# description: >-
#   A use of donated funds is charitable only if all of these are true:
#
#   (a) it is for a charitable purpose;
#
#   (b) it is in line with MLT’s mission.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "charitable-purpose"
#     - "within-mission"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "charitable-use-of-funds"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# charitable-purpose: whether it is for a charitable purpose; true or false
# within-mission: whether it is in line with MLT’s mission; true or false
told_fact("charitable-purpose") := input.facts["charitable-purpose"] if is_boolean(input.facts["charitable-purpose"])

told_fact("within-mission") := input.facts["within-mission"] if is_boolean(input.facts["within-mission"])

fact_pairs contains [id, value] if {
	some id in ["charitable-purpose", "within-mission"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["charitable-purpose", "within-mission"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is for a charitable purpose
met contains "charitable" if facts["charitable-purpose"] == true

# (b) it is in line with MLT’s mission
met contains "mission" if facts["within-mission"] == true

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
#     charitable: "All funds are used for charitable purposes."
#     mission: "In line with MLT’s mission."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "A well-functioning garden group"
# description: >-
#   A garden needs enough people to keep it open and cared for.
#   A group with fewer works to bring more in, and MLT may step in to recruit.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-well-functioning-garden-group"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-well-functioning-garden-group"
#     title: "A well-functioning garden group"
#     comments: "file://./comments.md#a-well-functioning-garden-group"
#     kind: "permission"
#     topic: "membership"
#     subject: "A garden group"
#     verb: "is"
#     action: "well-functioning"
#     facts:
#       - id: "active-members"
#         type: "number"
#         label: "the number of the group’s active members"
#     requirements:
#       - id: "five-members"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "active-members", compare: "at-least", to: {number: 5}}
#         reason: "A garden group has at least five active members,
#           and works to have more."
#     standard: "growth.fairgarden.org/policies/minimum-members"
#     bindsFollowers: true
package handbook.mlt.policies["a-well-functioning-garden-group"]

import rego.v1

# METADATA
# title: "A well-functioning garden group"
# description: >-
#   A garden group is well-functioning only if the number of the group’s active
#   members is at least 5.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "membership"
#   facts:
#     - "active-members"
#   standard: "growth.fairgarden.org/policies/minimum-members"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "growth.fairgarden.org/policies/minimum-members"
#       - "a-well-functioning-garden-group"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# active-members: the number of the group’s active members; a number
told_fact("active-members") := input.facts["active-members"] if is_number(input.facts["active-members"])

fact_pairs contains ["active-members", value] if value := told_fact("active-members")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["active-members"] if not "active-members" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of the group’s active members is at least 5
met contains "five-members" if facts["active-members"] >= 5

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
#     "five-members": "A garden group has at least five active members,
#       and works to have more."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

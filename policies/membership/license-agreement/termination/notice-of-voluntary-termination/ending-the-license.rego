# METADATA
# title: "Ending the license"
# description: >-
#   The garden stays a garden when a group leaves:
#   what grows there, and what was given to it, stays with it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#ending-the-license"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "ending-the-license"
#     title: "Ending the license"
#     comments: "file://./comments.md#ending-the-license"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A garden group"
#     action: "end its license"
#     facts:
#       - id: "notice-days"
#         type: "number"
#         label: "the time between the written notice to MLT’s Board
#           and the end"
#         unit: "days"
#       - id: "in-writing"
#         type: "yes-no"
#         label: "the notice was in writing"
#         negative: "the notice was not in writing"
#     requirements:
#       - id: "thirty-days"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "notice-days", compare: "at-least", to: {number: 30}}
#         reason: "Give MLT’s Board of Directors 30 days’ notice."
#       - id: "written"
#         condition: {match: "all", tests: [{fact: "in-writing", is: true}]}
#         reason: "The notice is in writing."
#     standard: "membership.fairgarden.org/policies/leaving"
#     bindsFollowers: true
package handbook.mlt.policies["ending-the-license"]

import rego.v1

# METADATA
# title: "Ending the license"
# description: >-
#   A garden group may end its license only if all of these are true:
#
#   (a) the time between the written notice to MLT’s Board
#   and the end is at least 30 days;
#
#   (b) the notice was in writing.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "notice-days"
#     - "in-writing"
#   standard: "membership.fairgarden.org/policies/leaving"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "membership.fairgarden.org/policies/leaving"
#       - "ending-the-license"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# notice-days: the time between the written notice to MLT’s Board and the end;
# a number of days
# in-writing: whether the notice was in writing; true or false
told_fact("notice-days") := input.facts["notice-days"] if is_number(input.facts["notice-days"])

told_fact("in-writing") := input.facts["in-writing"] if is_boolean(input.facts["in-writing"])

fact_pairs contains [id, value] if {
	some id in ["notice-days", "in-writing"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["notice-days", "in-writing"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between the written notice to MLT’s Board
#     and the end is at least 30 days
met contains "thirty-days" if facts["notice-days"] >= 30

# (b) the notice was in writing
met contains "written" if facts["in-writing"] == true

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
#     "thirty-days": "Give MLT’s Board of Directors 30 days’ notice."
#     written: "The notice is in writing."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

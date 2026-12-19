# METADATA
# title: "The first steps of a grievance, in time"
# description: >-
#   A garden that has fallen behind hears what is wrong,
#   in conversation and then in writing, and gets a hearing,
#   without the matter dragging on.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-first-steps-of-a-grievance-in-time"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlt-grievance-steps-in-time"
#     title: "The first steps of a grievance, in time"
#     comments: "file://./comments.md#the-first-steps-of-a-grievance-in-time"
#     kind: "permission"
#     topic: "grievances"
#     subject: "The first three steps of a grievance against a garden group"
#     verb: "are"
#     action: "done in time"
#     facts:
#       - id: "days-taken"
#         type: "number"
#         label: "the time taken from the informal conversation to the
#           written warning"
#         unit: "days"
#       - id: "extended"
#         type: "yes-no"
#         label: "the Garden Operations and Maintenance Committee approved
#           an extension"
#         negative: "there is no approved extension"
#     requirements:
#       - id: "thirty-days"
#         condition:
#           match: "all"
#           tests: [{fact: "days-taken", compare: "at-most", to: {number: 30}}]
#         unless: {match: "all", tests: [{fact: "extended", is: true}]}
#         reason: "Steps one to three are done within 30 days."
#       - id: "extension"
#         condition:
#           match: "all"
#           tests: [{fact: "days-taken", compare: "at-most", to: {number: 45}}]
#         reason: "An extension adds no more than 15 days."
#     standard: "membership.fairgarden.org/policies/grievance-timing"
#     bindsFollowers: true
package handbook.mlt.policies["mlt-grievance-steps-in-time"]

import rego.v1

# METADATA
# title: "The first steps of a grievance, in time"
# description: >-
#   The first three steps of a grievance against a garden group are done in time
#   only if all of these are true:
#
#   (a) the time taken from the informal conversation to the written warning is
#   at most 30 days, unless the Garden Operations
#   and Maintenance Committee approved an extension;
#
#   (b) the time taken from the informal conversation to the written warning is
#   at most 45 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "days-taken"
#     - "extended"
#   standard: "membership.fairgarden.org/policies/grievance-timing"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "membership.fairgarden.org/policies/grievance-timing"
#       - "mlt-grievance-steps-in-time"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# days-taken: the time taken from the informal conversation to the written
# warning; a number of days
# extended: whether the Garden Operations and Maintenance Committee approved an
# extension; true or false
told_fact("days-taken") := input.facts["days-taken"] if is_number(input.facts["days-taken"])

told_fact("extended") := input.facts.extended if is_boolean(input.facts.extended)

fact_pairs contains [id, value] if {
	some id in ["days-taken", "extended"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["days-taken", "extended"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time taken from the informal conversation to the written warning is at
#     most 30 days, unless the Garden Operations and Maintenance Committee
#     approved an extension
met contains "thirty-days" if facts["days-taken"] <= 30

# (b) the time taken from the informal conversation to the written warning is at
#     most 45 days
met contains "extension" if facts["days-taken"] <= 45

# When (a) is not asked.
waived contains "thirty-days" if facts.extended == true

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
#     "thirty-days": "Steps one to three are done within 30 days."
#     extension: "An extension adds no more than 15 days."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

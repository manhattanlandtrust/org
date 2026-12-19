# METADATA
# title: "Reporting an injury or loss"
# description: "MLT insures the land, and its insurer has to hear quickly."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reporting-an-injury-or-loss"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "reporting-an-injury-or-loss"
#     title: "Reporting an injury or loss"
#     comments: "file://./comments.md#reporting-an-injury-or-loss"
#     kind: "permission"
#     topic: "safety"
#     subject: "A report of an injury, loss or damage"
#     verb: "is"
#     action: "made in time"
#     facts:
#       - id: "days-since"
#         type: "number"
#         label: "the time between the injury, loss or damage and the report"
#         unit: "days"
#       - id: "to-the-right-person"
#         type: "yes-no"
#         label: "it went to the chair of MLT’s Garden Operations Committee, or,
#           if they could not be reached, MLT’s Executive Director
#           or an officer of its Board"
#         negative: "it did not go to the Garden Operations Committee’s chair,
#           the Executive Director or an officer"
#     requirements:
#       - id: "three-days"
#         condition:
#           match: "all"
#           tests: [{fact: "days-since", compare: "at-most", to: {number: 3}}]
#         reason: "Tell MLT within 3 days."
#       - id: "right-person"
#         condition:
#           match: "all"
#           tests: [{fact: "to-the-right-person", is: true}]
#         reason: "Tell the chair of the Garden Operations Committee,
#           or else the Executive Director or a Board officer."
#     standard: "operations.fairgarden.org/policies/incident-reports"
#     bindsFollowers: true
package handbook.mlt.policies["reporting-an-injury-or-loss"]

import rego.v1

# METADATA
# title: "Reporting an injury or loss"
# description: >-
#   A report of an injury, loss or damage is made in time only
#   if all of these are true:
#
#   (a) the time between the injury, loss or damage
#   and the report is at most 3 days;
#
#   (b) it went to the chair of MLT’s Garden Operations Committee, or,
#   if they could not be reached, MLT’s Executive Director
#   or an officer of its Board.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "days-since"
#     - "to-the-right-person"
#   standard: "operations.fairgarden.org/policies/incident-reports"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/incident-reports"
#       - "reporting-an-injury-or-loss"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# days-since: the time between the injury, loss or damage and the report;
# a number of days
# to-the-right-person: whether it went to the chair of MLT’s Garden Operations
# Committee, or, if they could not be reached, MLT’s Executive Director
# or an officer of its Board; true or false
told_fact("days-since") := input.facts["days-since"] if is_number(input.facts["days-since"])

told_fact("to-the-right-person") := input.facts["to-the-right-person"] if is_boolean(input.facts["to-the-right-person"])

fact_pairs contains [id, value] if {
	some id in ["days-since", "to-the-right-person"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["days-since", "to-the-right-person"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between the injury, loss or damage
#     and the report is at most 3 days
met contains "three-days" if facts["days-since"] <= 3

# (b) it went to the chair of MLT’s Garden Operations Committee, or,
#     if they could not be reached, MLT’s Executive Director
#     or an officer of its Board
met contains "right-person" if facts["to-the-right-person"] == true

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
#     "three-days": "Tell MLT within 3 days."
#     "right-person": "Tell the chair of the Garden Operations Committee,
#       or else the Executive Director or a Board officer."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

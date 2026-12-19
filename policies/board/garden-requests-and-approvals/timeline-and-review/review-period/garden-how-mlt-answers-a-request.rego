# METADATA
# title: "How MLT answers a request"
# description: >-
#   A garden knows when to hear back, and a request that cannot wait says so.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#how-mlt-answers-a-request"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-how-mlt-answers-a-request"
#     title: "How MLT answers a request"
#     comments: "file://./comments.md#how-mlt-answers-a-request"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT’s answer to a complete request"
#     verb: "is"
#     action: "in the usual time"
#     facts:
#       - id: "business-days"
#         type: "number"
#         label: "the time between a complete request and MLT’s answer"
#         unit: "business days"
#     requirements:
#       - id: "ten-days"
#         condition:
#           match: "all"
#           tests:
#             - {fact: "business-days", compare: "at-most", to: {number: 10}}
#         reason: "MLT typically answers a complete request within 10
#           business days."
#     standard: "finances.fairgarden.org/policies/approval-responses"
#     bindsFollowers: true
package handbook.mlt.policies["garden-how-mlt-answers-a-request"]

import rego.v1

# METADATA
# title: "How MLT answers a request"
# description: >-
#   MLT’s answer to a complete request is in the usual time only
#   if the time between a complete request and MLT’s answer is at most 10
#   business days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "business-days"
#   standard: "finances.fairgarden.org/policies/approval-responses"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# business-days: the time between a complete request and MLT’s answer;
# a number of business days
told_fact("business-days") := input.facts["business-days"] if is_number(input.facts["business-days"])

fact_pairs contains ["business-days", value] if value := told_fact("business-days")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["business-days"] if not "business-days" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between a complete request and MLT’s answer is at most 10
#     business days
met contains "ten-days" if facts["business-days"] <= 10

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
#     "ten-days": "MLT typically answers a complete request within 10
#       business days."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

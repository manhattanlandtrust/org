# METADATA
# title: "Depositing what a box collects"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#depositing-what-a-box-collects"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "depositing-what-a-box-collects"
#     title: "Depositing what a box collects"
#     comments: "file://./comments.md#depositing-what-a-box-collects"
#     kind: "permission"
#     topic: "money"
#     subject: "What a donation box collected"
#     verb: "is"
#     action: "deposited in time"
#     facts:
#       - id: "days-since-collected"
#         type: "number"
#         label: "the time between collecting it
#           and depositing it in the designated MLT account"
#         unit: "days"
#     requirements:
#       - id: "in-time"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-since-collected"
#               compare: "at-most"
#               to: {number: 45}
#         reason: "It is deposited within the Agreement’s 45 days."
#     bindsFollowers: true
package handbook.mlt.policies["depositing-what-a-box-collects"]

import rego.v1

# METADATA
# title: "Depositing what a box collects"
# description: >-
#   What a donation box collected is deposited in time only
#   if the time between collecting it and depositing it in the designated MLT
#   account is at most 45 days.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "days-since-collected"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "depositing-what-a-box-collects"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# days-since-collected: the time between collecting it
# and depositing it in the designated MLT account; a number of days
told_fact("days-since-collected") := input.facts["days-since-collected"] if {
	is_number(input.facts["days-since-collected"])
}

fact_pairs contains ["days-since-collected", value] if value := told_fact("days-since-collected")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["days-since-collected"] if not "days-since-collected" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between collecting it and depositing it in the designated MLT
#     account is at most 45 days
met contains "in-time" if facts["days-since-collected"] <= 45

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
#   reason_words: {"in-time": "It is deposited within the Agreement’s 45 days."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()

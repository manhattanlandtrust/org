# METADATA
# title: "Helping with the insurance"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#helping-with-the-insurance"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "helping-with-the-insurance"
#     title: "Helping with the insurance"
#     comments: "file://./comments.md#helping-with-the-insurance"
#     kind: "permission"
#     topic: "safety"
#     subject: "A garden group"
#     verb: "is"
#     action: "doing its part for the insurance"
#     facts:
#       - id: "forms-assisted"
#         type: "yes-no"
#         label: "it helped MLT with the forms for its general
#           liability insurance"
#         negative: "it did not help with the insurance forms"
#     requirements:
#       - id: "helped"
#         condition: {match: "all", tests: [{fact: "forms-assisted", is: true}]}
#         reason: "Help MLT with the forms its insurance needs."
#     standard: "operations.fairgarden.org/policies/insurance"
#     bindsFollowers: true
package handbook.mlt.policies["helping-with-the-insurance"]

import rego.v1

# METADATA
# title: "Helping with the insurance"
# description: >-
#   A garden group is doing its part for the insurance only
#   if it helped MLT with the forms for its general liability insurance.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "safety"
#   facts:
#     - "forms-assisted"
#   standard: "operations.fairgarden.org/policies/insurance"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "operations.fairgarden.org/policies/insurance"
#       - "helping-with-the-insurance"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# forms-assisted: whether it helped MLT with the forms for its general liability
# insurance; true or false
told_fact("forms-assisted") := input.facts["forms-assisted"] if is_boolean(input.facts["forms-assisted"])

fact_pairs contains ["forms-assisted", value] if value := told_fact("forms-assisted")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["forms-assisted"] if not "forms-assisted" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it helped MLT with the forms for its general liability insurance
met contains "helped" if facts["forms-assisted"] == true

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
#   reason_words: {helped: "Help MLT with the forms its insurance needs."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()

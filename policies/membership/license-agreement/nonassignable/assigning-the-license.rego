# METADATA
# title: "Assigning the license"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#assigning-the-license"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "assigning-the-license"
#     title: "Assigning the license"
#     comments: "file://./comments.md#assigning-the-license"
#     kind: "permission"
#     topic: "spaces"
#     subject: "A dealing of the garden group’s with this Agreement"
#     action: "go ahead"
#     facts:
#       - id: "transfers-it"
#         type: "yes-no"
#         label: "it assigns, transfers, mortgages or encumbers the Agreement"
#         negative: "it does not assign, transfer,
#           mortgage or encumber the Agreement"
#     requirements:
#       - id: "never"
#         condition: {match: "all", tests: [{fact: "transfers-it", is: false}]}
#         reason: "The Agreement cannot be assigned or transferred in any way."
#     bindsFollowers: true
package handbook.mlt.policies["assigning-the-license"]

import rego.v1

# METADATA
# title: "Assigning the license"
# description: >-
#   A dealing of the garden group’s with this Agreement may go ahead only
#   if it does not assign, transfer, mortgage or encumber the Agreement.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "spaces"
#   facts:
#     - "transfers-it"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "assigning-the-license"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# transfers-it: whether it assigns, transfers, mortgages
# or encumbers the Agreement; true or false
told_fact("transfers-it") := input.facts["transfers-it"] if is_boolean(input.facts["transfers-it"])

fact_pairs contains ["transfers-it", value] if value := told_fact("transfers-it")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["transfers-it"] if not "transfers-it" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it does not assign, transfer, mortgage or encumber the Agreement
met contains "never" if facts["transfers-it"] == false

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
#     never: "The Agreement cannot be assigned or transferred in any way."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

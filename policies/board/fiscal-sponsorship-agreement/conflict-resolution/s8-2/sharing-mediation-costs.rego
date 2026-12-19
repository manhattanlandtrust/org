# METADATA
# title: "Sharing the cost of mediation"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#sharing-the-cost-of-mediation"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "sharing-mediation-costs"
#     title: "Sharing the cost of mediation"
#     comments: "file://./comments.md#sharing-the-cost-of-mediation"
#     kind: "permission"
#     topic: "grievances"
#     subject: "A share of the cost of mediation"
#     verb: "is"
#     action: "as agreed"
#     facts:
#       - id: "equal-shares"
#         type: "yes-no"
#         label: "MLT and the garden pay equal shares"
#         negative: "the shares are unequal"
#       - id: "agreed-otherwise"
#         type: "yes-no"
#         label: "they agreed otherwise, in writing"
#         negative: "they agreed nothing else in writing"
#     requirements:
#       - id: "equal"
#         condition: {match: "all", tests: [{fact: "equal-shares", is: true}]}
#         unless: {match: "all", tests: [{fact: "agreed-otherwise", is: true}]}
#         reason: "Costs are shared equally unless otherwise agreed in writing."
#     bindsFollowers: true
package handbook.mlt.policies["sharing-mediation-costs"]

import rego.v1

# METADATA
# title: "Sharing the cost of mediation"
# description: >-
#   A share of the cost of mediation is as agreed only if MLT
#   and the garden pay equal shares, unless they agreed otherwise, in writing.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "grievances"
#   facts:
#     - "equal-shares"
#     - "agreed-otherwise"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "sharing-mediation-costs"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# equal-shares: whether MLT and the garden pay equal shares; true or false
# agreed-otherwise: whether they agreed otherwise, in writing; true or false
told_fact("equal-shares") := input.facts["equal-shares"] if is_boolean(input.facts["equal-shares"])

told_fact("agreed-otherwise") := input.facts["agreed-otherwise"] if is_boolean(input.facts["agreed-otherwise"])

fact_pairs contains [id, value] if {
	some id in ["equal-shares", "agreed-otherwise"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["equal-shares", "agreed-otherwise"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT and the garden pay equal shares, unless they agreed otherwise,
#     in writing
met contains "equal" if facts["equal-shares"] == true

# When (a) is not asked.
waived contains "equal" if facts["agreed-otherwise"] == true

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
#     equal: "Costs are shared equally unless otherwise agreed in writing."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

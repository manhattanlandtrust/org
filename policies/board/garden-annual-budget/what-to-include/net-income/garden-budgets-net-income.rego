# METADATA
# title: "A budget’s net income"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-budgets-net-income"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-budgets-net-income"
#     title: "A budget’s net income"
#     comments: "file://./comments.md#a-budgets-net-income"
#     kind: "permission"
#     topic: "money"
#     subject: "A budget’s net income"
#     verb: "is"
#     action: "stated"
#     facts:
#       - id: "calculated"
#         type: "yes-no"
#         label: "the difference between revenue and expenses is calculated"
#         negative: "it is not calculated"
#       - id: "surplus-or-deficit"
#         type: "yes-no"
#         label: "it says whether it expects a surplus or a deficit"
#         negative: "it does not say"
#     requirements:
#       - id: "calculated"
#         condition: {match: "all", tests: [{fact: "calculated", is: true}]}
#         reason: "Calculate the difference."
#       - id: "surplus-or-deficit"
#         condition:
#           match: "all"
#           tests: [{fact: "surplus-or-deficit", is: true}]
#         reason: "Say whether it is a surplus or a deficit."
#     bindsFollowers: true
package handbook.mlt.policies["garden-budgets-net-income"]

import rego.v1

# METADATA
# title: "A budget’s net income"
# description: >-
#   A budget’s net income is stated only if all of these are true:
#
#   (a) the difference between revenue and expenses is calculated;
#
#   (b) it says whether it expects a surplus or a deficit.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "calculated"
#     - "surplus-or-deficit"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# calculated: whether the difference between revenue and expenses is calculated;
# true or false
# surplus-or-deficit: whether it says whether it expects a surplus or a deficit;
# true or false
told_fact("calculated") := input.facts.calculated if is_boolean(input.facts.calculated)

told_fact("surplus-or-deficit") := input.facts["surplus-or-deficit"] if is_boolean(input.facts["surplus-or-deficit"])

fact_pairs contains [id, value] if {
	some id in ["calculated", "surplus-or-deficit"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["calculated", "surplus-or-deficit"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the difference between revenue and expenses is calculated
met contains "calculated" if facts.calculated == true

# (b) it says whether it expects a surplus or a deficit
met contains "surplus-or-deficit" if facts["surplus-or-deficit"] == true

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
#     calculated: "Calculate the difference."
#     "surplus-or-deficit": "Say whether it is a surplus or a deficit."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

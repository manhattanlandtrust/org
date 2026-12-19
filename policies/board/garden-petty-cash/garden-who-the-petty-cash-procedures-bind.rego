# METADATA
# title: "Who the petty cash procedures bind"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#who-the-petty-cash-procedures-bind"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-who-the-petty-cash-procedures-bind"
#     title: "Who the petty cash procedures bind"
#     comments: "file://./comments.md#who-the-petty-cash-procedures-bind"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden"
#     verb: "is"
#     action: "bound by these procedures"
#     facts:
#       - id: "sponsored"
#         type: "yes-no"
#         label: "it is under the Fiscal Sponsorship Agreement"
#         negative: "it is not sponsored by MLT"
#     requirements:
#       - id: "sponsored"
#         condition: {match: "all", tests: [{fact: "sponsored", is: true}]}
#         reason: "They apply to all Gardens under the Fiscal
#           Sponsorship Agreement."
#     bindsFollowers: true
package handbook.mlt.policies["garden-who-the-petty-cash-procedures-bind"]

import rego.v1

# METADATA
# title: "Who the petty cash procedures bind"
# description: >-
#   A garden is bound by these procedures only if it is under the Fiscal
#   Sponsorship Agreement.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "sponsored"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# sponsored: whether it is under the Fiscal Sponsorship Agreement; true or false
told_fact("sponsored") := input.facts.sponsored if is_boolean(input.facts.sponsored)

fact_pairs contains ["sponsored", value] if value := told_fact("sponsored")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["sponsored"] if not "sponsored" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is under the Fiscal Sponsorship Agreement
met contains "sponsored" if facts.sponsored == true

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
#     sponsored: "They apply to all Gardens under the Fiscal
#       Sponsorship Agreement."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

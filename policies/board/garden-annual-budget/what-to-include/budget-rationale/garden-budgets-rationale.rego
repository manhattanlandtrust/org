# METADATA
# title: "A budget’s rationale"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-budgets-rationale"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-budgets-rationale"
#     title: "A budget’s rationale"
#     comments: "file://./comments.md#a-budgets-rationale"
#     kind: "permission"
#     topic: "money"
#     subject: "A budget"
#     verb: "is"
#     action: "explained"
#     facts:
#       - id: "assumptions-explained"
#         type: "yes-no"
#         label: "it explains its major assumptions"
#         negative: "it explains nothing"
#     requirements:
#       - id: "assumptions-explained"
#         condition:
#           match: "all"
#           tests: [{fact: "assumptions-explained", is: true}]
#         reason: "Briefly explain major assumptions."
#     bindsFollowers: true
package handbook.mlt.policies["garden-budgets-rationale"]

import rego.v1

# METADATA
# title: "A budget’s rationale"
# description: >-
#   A budget is explained only if it explains its major assumptions.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "assumptions-explained"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# assumptions-explained: whether it explains its major assumptions;
# true or false
told_fact("assumptions-explained") := input.facts["assumptions-explained"] if {
	is_boolean(input.facts["assumptions-explained"])
}

fact_pairs contains ["assumptions-explained", value] if value := told_fact("assumptions-explained")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["assumptions-explained"] if not "assumptions-explained" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it explains its major assumptions
met contains "assumptions-explained" if facts["assumptions-explained"] == true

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
#     "assumptions-explained": "Briefly explain major assumptions."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

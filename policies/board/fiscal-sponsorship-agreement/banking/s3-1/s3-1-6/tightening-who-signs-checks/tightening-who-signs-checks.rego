# METADATA
# title: "Tightening who signs a garden’s checks"
# description: >-
#   Who signs a garden’s checks is the strongest control MLT has,
#   and it is tightened only where a garden has not kept to MLT’s policies.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#tightening-who-signs-a-gardens-checks"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "tightening-who-signs-checks"
#     title: "Tightening who signs a garden’s checks"
#     comments: "file://./comments.md#tightening-who-signs-a-gardens-checks"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT"
#     action: "tighten a garden’s check-signing controls"
#     facts:
#       - id: "policies-violated"
#         type: "yes-no"
#         label: "the garden has violated MLT’s policies"
#         negative: "the garden has kept to MLT’s policies"
#     requirements:
#       - id: "violated"
#         condition:
#           match: "all"
#           tests: [{fact: "policies-violated", is: true}]
#         reason: "MLT tightens check signing where policies are violated."
#     bindsFollowers: true
package handbook.mlt.policies["tightening-who-signs-checks"]

import rego.v1

# METADATA
# title: "Tightening who signs a garden’s checks"
# description: >-
#   MLT may tighten a garden’s check-signing controls only
#   if the garden has violated MLT’s policies.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "policies-violated"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "tightening-who-signs-checks"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# policies-violated: whether the garden has violated MLT’s policies;
# true or false
told_fact("policies-violated") := input.facts["policies-violated"] if is_boolean(input.facts["policies-violated"])

fact_pairs contains ["policies-violated", value] if value := told_fact("policies-violated")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["policies-violated"] if not "policies-violated" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the garden has violated MLT’s policies
met contains "violated" if facts["policies-violated"] == true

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
#     violated: "MLT tightens check signing where policies are violated."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

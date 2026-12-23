# METADATA
# title: "Nothing illegal in a garden"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#nothing-illegal-in-a-garden"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "nothing-illegal-in-a-garden"
#     title: "Nothing illegal in a garden"
#     comments: "file://./comments.md#nothing-illegal-in-a-garden"
#     kind: "permission"
#     topic: "conduct"
#     subject: "An activity"
#     action: "take place in a garden or on its sidewalk"
#     facts:
#       - id: "illegal-or-nuisance"
#         type: "yes-no"
#         label: "it is illegal, or a nuisance: the sale
#           or use of illegal drugs, gambling or loud music, for example"
#         negative: "it is neither illegal nor a nuisance"
#     requirements:
#       - id: "illegal-or-nuisance"
#         condition:
#           match: "all"
#           tests: [{fact: "illegal-or-nuisance", is: false}]
#         reason: "No illegal activity or nuisance is permitted,
#           including illegal drug sales or use,
#           gambling or playing of loud music."
#     bindsFollowers: true
package handbook.mlt.policies["nothing-illegal-in-a-garden"]

import rego.v1

# METADATA
# title: "Nothing illegal in a garden"
# description: >-
#   An activity may take place in a garden or on its sidewalk only
#   if it is neither illegal nor a nuisance.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "illegal-or-nuisance"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "nothing-illegal-in-a-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# illegal-or-nuisance: whether it is illegal, or a nuisance:
# the sale or use of illegal drugs, gambling or loud music, for example;
# true or false
told_fact("illegal-or-nuisance") := input.facts["illegal-or-nuisance"] if is_boolean(input.facts["illegal-or-nuisance"])

fact_pairs contains ["illegal-or-nuisance", value] if value := told_fact("illegal-or-nuisance")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["illegal-or-nuisance"] if not "illegal-or-nuisance" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is neither illegal nor a nuisance
met contains "illegal-or-nuisance" if facts["illegal-or-nuisance"] == false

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
#     "illegal-or-nuisance": "No illegal activity or nuisance is permitted,
#       including illegal drug sales or use, gambling or playing of loud music."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "Annual conflict of interest statements"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#annual-conflict-of-interest-statements"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "annual-conflict-statements"
#     title: "Annual conflict of interest statements"
#     comments: "file://./comments.md#annual-conflict-of-interest-statements"
#     kind: "permission"
#     topic: "conduct"
#     subject: "A Director’s, principal officer’s
#       or committee member’s annual statement"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "received-policy"
#         type: "yes-no"
#         label: "it says they received the conflict of interest policy"
#         negative: "it does not say they received the policy"
#       - id: "read-policy"
#         type: "yes-no"
#         label: "it says they read and understand it"
#         negative: "it does not say they read it"
#       - id: "agreed-to-comply"
#         type: "yes-no"
#         label: "it says they agree to comply with it"
#         negative: "it does not say they agree to comply"
#       - id: "understands-charitable-purpose"
#         type: "yes-no"
#         label: "it says they understand MLT must engage mostly in its
#           tax-exempt purposes to keep its exemption"
#         negative: "it does not say they understand MLT’s charitable purpose"
#     requirements:
#       - id: "received"
#         condition:
#           match: "all"
#           tests: [{fact: "received-policy", is: true}]
#         reason: "It says they received the policy."
#       - id: "read"
#         condition: {match: "all", tests: [{fact: "read-policy", is: true}]}
#         reason: "It says they read and understand it."
#       - id: "comply"
#         condition:
#           match: "all"
#           tests: [{fact: "agreed-to-comply", is: true}]
#         reason: "It says they agree to comply."
#       - id: "purpose"
#         condition:
#           match: "all"
#           tests: [{fact: "understands-charitable-purpose", is: true}]
#         reason: "It says they understand MLT’s charitable purpose."
#     standard: "procedure.fairgarden.org/policies/annual-disclosures"
package handbook.mlt.policies["annual-conflict-statements"]

import rego.v1

# METADATA
# title: "Annual conflict of interest statements"
# description: >-
#   A Director’s, principal officer’s or committee member’s annual statement is
#   complete only if all of these are true:
#
#   (a) it says they received the conflict of interest policy;
#
#   (b) it says they read and understand it;
#
#   (c) it says they agree to comply with it;
#
#   (d) it says they understand MLT must engage mostly in its tax-exempt
#   purposes to keep its exemption.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "received-policy"
#     - "read-policy"
#     - "agreed-to-comply"
#     - "understands-charitable-purpose"
#   standard: "procedure.fairgarden.org/policies/annual-disclosures"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# received-policy: whether it says they received the conflict of interest
# policy; true or false
# read-policy: whether it says they read and understand it; true or false
# agreed-to-comply: whether it says they agree to comply with it; true or false
# understands-charitable-purpose: whether it says they understand MLT must
# engage mostly in its tax-exempt purposes to keep its exemption; true or false
told_fact("received-policy") := input.facts["received-policy"] if is_boolean(input.facts["received-policy"])

told_fact("read-policy") := input.facts["read-policy"] if is_boolean(input.facts["read-policy"])

told_fact("agreed-to-comply") := input.facts["agreed-to-comply"] if is_boolean(input.facts["agreed-to-comply"])

told_fact("understands-charitable-purpose") := input.facts["understands-charitable-purpose"] if {
	is_boolean(input.facts["understands-charitable-purpose"])
}

fact_pairs contains [id, value] if {
	some id in ["received-policy", "read-policy", "agreed-to-comply", "understands-charitable-purpose"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["received-policy", "read-policy", "agreed-to-comply", "understands-charitable-purpose"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it says they received the conflict of interest policy
met contains "received" if facts["received-policy"] == true

# (b) it says they read and understand it
met contains "read" if facts["read-policy"] == true

# (c) it says they agree to comply with it
met contains "comply" if facts["agreed-to-comply"] == true

# (d) it says they understand MLT must engage mostly in its tax-exempt purposes
#     to keep its exemption
met contains "purpose" if facts["understands-charitable-purpose"] == true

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
#     received: "It says they received the policy."
#     read: "It says they read and understand it."
#     comply: "It says they agree to comply."
#     purpose: "It says they understand MLT’s charitable purpose."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "Petty cash on the form"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#petty-cash-on-the-form"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "petty-cash-on-the-form"
#     title: "Petty cash on the form"
#     comments: "file://./comments.md#petty-cash-on-the-form"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s petty cash"
#     verb: "is"
#     action: "approved on the form"
#     facts:
#       - id: "approved"
#         type: "yes-no"
#         label: "the form approves it, up to its maximum"
#         negative: "the form does not approve it"
#       - id: "custodian-signed"
#         type: "yes-no"
#         label: "its custodian signed the Petty Cash Custodian Acknowledgment"
#         negative: "its custodian has not signed"
#     requirements:
#       - id: "approved"
#         condition: {match: "all", tests: [{fact: "approved", is: true}]}
#         reason: "Petty cash is approved on the form."
#       - id: "custodian-signed"
#         condition:
#           match: "all"
#           tests: [{fact: "custodian-signed", is: true}]
#         reason: "The custodian signs the acknowledgment."
#     bindsFollowers: true
package handbook.mlt.policies["petty-cash-on-the-form"]

import rego.v1

# METADATA
# title: "Petty cash on the form"
# description: >-
#   A garden’s petty cash is approved on the form only if all of these are true:
#
#   (a) the form approves it, up to its maximum;
#
#   (b) its custodian signed the Petty Cash Custodian Acknowledgment.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "approved"
#     - "custodian-signed"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# approved: whether the form approves it, up to its maximum; true or false
# custodian-signed: whether its custodian signed the Petty Cash Custodian
# Acknowledgment; true or false
told_fact("approved") := input.facts.approved if is_boolean(input.facts.approved)

told_fact("custodian-signed") := input.facts["custodian-signed"] if is_boolean(input.facts["custodian-signed"])

fact_pairs contains [id, value] if {
	some id in ["approved", "custodian-signed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["approved", "custodian-signed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the form approves it, up to its maximum
met contains "approved" if facts.approved == true

# (b) its custodian signed the Petty Cash Custodian Acknowledgment
met contains "custodian-signed" if facts["custodian-signed"] == true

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
#     approved: "Petty cash is approved on the form."
#     "custodian-signed": "The custodian signs the acknowledgment."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

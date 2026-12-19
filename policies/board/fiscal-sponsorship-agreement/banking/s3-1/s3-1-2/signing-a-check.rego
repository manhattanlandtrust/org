# METADATA
# title: "Signing a check"
# description: "No one person can spend a garden’s money alone."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#signing-a-check"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "signing-a-check"
#     title: "Signing a check"
#     comments: "file://./comments.md#signing-a-check"
#     kind: "permission"
#     topic: "money"
#     subject: "A check from a garden’s sub-account"
#     action: "be paid"
#     facts:
#       - id: "authorized-signatures"
#         type: "number"
#         label: "the number of the four authorized signers who signed it"
#       - id: "sponsor-signer-required"
#         type: "yes-no"
#         label: "the garden’s financial controls require an MLT signer on
#           every check"
#         negative: "the garden’s financial controls do not require an MLT
#           signer on every check"
#       - id: "sponsor-signed"
#         type: "yes-no"
#         label: "one of MLT’s signers signed it"
#         negative: "none of MLT’s signers signed it"
#     requirements:
#       - id: "two-signers"
#         condition:
#           match: "all"
#           tests:
#             - fact: "authorized-signatures"
#               compare: "at-least"
#               to: {number: 2}
#         reason: "Any two of the four authorized signers sign each check."
#       - id: "mlt-signer"
#         condition: {match: "all", tests: [{fact: "sponsor-signed", is: true}]}
#         unless:
#           match: "all"
#           tests: [{fact: "sponsor-signer-required", is: false}]
#         reason: "This garden’s checks are signed by one of MLT’s signers too."
#     standard: "finances.fairgarden.org/policies/check-signing"
#     bindsFollowers: true
package handbook.mlt.policies["signing-a-check"]

import rego.v1

# METADATA
# title: "Signing a check"
# description: >-
#   A check from a garden’s sub-account may be paid only
#   if all of these are true:
#
#   (a) the number of the four authorized signers who signed it is at least 2;
#
#   (b) one of MLT’s signers signed it, unless the garden’s financial controls
#   do not require an MLT signer on every check.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "authorized-signatures"
#     - "sponsor-signer-required"
#     - "sponsor-signed"
#   standard: "finances.fairgarden.org/policies/check-signing"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/check-signing"
#       - "signing-a-check"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# authorized-signatures: the number of the four authorized signers
# who signed it; a number
# sponsor-signer-required: whether the garden’s financial controls require an
# MLT signer on every check; true or false
# sponsor-signed: whether one of MLT’s signers signed it; true or false
told_fact("authorized-signatures") := input.facts["authorized-signatures"] if {
	is_number(input.facts["authorized-signatures"])
}

told_fact("sponsor-signer-required") := input.facts["sponsor-signer-required"] if {
	is_boolean(input.facts["sponsor-signer-required"])
}

told_fact("sponsor-signed") := input.facts["sponsor-signed"] if is_boolean(input.facts["sponsor-signed"])

fact_pairs contains [id, value] if {
	some id in ["authorized-signatures", "sponsor-signer-required", "sponsor-signed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["authorized-signatures", "sponsor-signer-required", "sponsor-signed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the number of the four authorized signers who signed it is at least 2
met contains "two-signers" if facts["authorized-signatures"] >= 2

# (b) one of MLT’s signers signed it, unless the garden’s financial controls do
#     not require an MLT signer on every check
met contains "mlt-signer" if facts["sponsor-signed"] == true

# When (b) is not asked.
waived contains "mlt-signer" if facts["sponsor-signer-required"] == false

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
#     "two-signers": "Any two of the four authorized signers sign each check."
#     "mlt-signer": "This garden’s checks are signed by one of MLT’s
#       signers too."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

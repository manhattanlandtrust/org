# METADATA
# title: "Signing for MLT"
# description: >-
#   Only those the Board authorizes sign MLT’s checks and contracts;
#   the President alone can sign what the Board authorized,
#   unless it asks for another signature.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#signing-for-mlt"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "signing-for-mlt"
#     title: "Signing for MLT"
#     comments: "file://./comments.md#signing-for-mlt"
#     kind: "permission"
#     topic: "money"
#     subject: "A check, note, contract or other document"
#     action: "be signed for MLT"
#     facts:
#       - id: "board-authorized"
#         type: "yes-no"
#         label: "whoever signs is authorized by the Board,
#           generally or for this"
#         negative: "whoever signs is not authorized by the Board"
#       - id: "extra-signature-required"
#         type: "yes-no"
#         label: "the Board asked for another signature"
#         negative: "the Board asked for no other signature"
#       - id: "extra-signature-given"
#         type: "yes-no"
#         label: "another authorized person signed too"
#         negative: "nobody else signed"
#     requirements:
#       - id: "authorized"
#         condition:
#           match: "all"
#           tests: [{fact: "board-authorized", is: true}]
#         reason: "Only those the Board authorizes sign for MLT."
#       - id: "second"
#         condition:
#           match: "all"
#           tests: [{fact: "extra-signature-given", is: true}]
#         unless:
#           match: "all"
#           tests: [{fact: "extra-signature-required", is: false}]
#         reason: "The Board asked for another signature on this."
#     standard: "finances.fairgarden.org/policies/signing-authority"
#     setBy: ["the-boards-banks-and-signers"]
package handbook.mlt.policies["signing-for-mlt"]

import rego.v1

# METADATA
# title: "Signing for MLT"
# description: >-
#   A check, note, contract or other document may be signed for MLT only
#   if all of these are true:
#
#   (a) whoever signs is authorized by the Board, generally or for this;
#
#   (b) another authorized person signed too, unless the Board asked for no
#   other signature.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "board-authorized"
#     - "extra-signature-required"
#     - "extra-signature-given"
#   standard: "finances.fairgarden.org/policies/signing-authority"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# board-authorized: whether whoever signs is authorized by the Board,
# generally or for this; true or false
# extra-signature-required: whether the Board asked for another signature;
# true or false
# extra-signature-given: whether another authorized person signed too;
# true or false
told_fact("board-authorized") := input.facts["board-authorized"] if is_boolean(input.facts["board-authorized"])

told_fact("extra-signature-required") := input.facts["extra-signature-required"] if {
	is_boolean(input.facts["extra-signature-required"])
}

told_fact("extra-signature-given") := input.facts["extra-signature-given"] if {
	is_boolean(input.facts["extra-signature-given"])
}

fact_pairs contains [id, value] if {
	some id in ["board-authorized", "extra-signature-required", "extra-signature-given"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["board-authorized", "extra-signature-required", "extra-signature-given"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) whoever signs is authorized by the Board, generally or for this
met contains "authorized" if facts["board-authorized"] == true

# (b) another authorized person signed too, unless the Board asked for no
#     other signature
met contains "second" if facts["extra-signature-given"] == true

# When (b) is not asked.
waived contains "second" if facts["extra-signature-required"] == false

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
#     authorized: "Only those the Board authorizes sign for MLT."
#     second: "The Board asked for another signature on this."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

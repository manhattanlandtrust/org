# METADATA
# title: "Employing staff"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#employing-staff"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "employing-staff"
#     title: "Employing staff"
#     comments: "file://./comments.md#employing-staff"
#     kind: "permission"
#     topic: "money"
#     subject: "Someone"
#     action: "be employed by MLT, or act as its agent"
#     facts:
#       - id: "board-appointed"
#         type: "yes-no"
#         label: "the Board appointed them"
#         negative: "the Board did not appoint them"
#       - id: "pay-authorized-by-majority"
#         type: "yes-no"
#         label: "a majority of the Board authorized their pay, if any"
#         negative: "nobody authorized their pay"
#     requirements:
#       - id: "appointed"
#         condition:
#           match: "all"
#           tests: [{fact: "board-appointed", is: true}]
#         reason: "The Board appoints MLT’s employees and agents."
#       - id: "pay"
#         condition:
#           match: "all"
#           tests: [{fact: "pay-authorized-by-majority", is: true}]
#         reason: "A majority of the Board authorizes what they are paid."
#     standard: "finances.fairgarden.org/policies/staff"
#     setBy: ["the-boards-executive-director"]
package handbook.mlt.policies["employing-staff"]

import rego.v1

# METADATA
# title: "Employing staff"
# description: >-
#   Someone may be employed by MLT, or act as its agent only
#   if all of these are true:
#
#   (a) the Board appointed them;
#
#   (b) a majority of the Board authorized their pay, if any.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "board-appointed"
#     - "pay-authorized-by-majority"
#   standard: "finances.fairgarden.org/policies/staff"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# board-appointed: whether the Board appointed them; true or false
# pay-authorized-by-majority: whether a majority of the Board authorized their
# pay, if any; true or false
told_fact("board-appointed") := input.facts["board-appointed"] if is_boolean(input.facts["board-appointed"])

told_fact("pay-authorized-by-majority") := input.facts["pay-authorized-by-majority"] if {
	is_boolean(input.facts["pay-authorized-by-majority"])
}

fact_pairs contains [id, value] if {
	some id in ["board-appointed", "pay-authorized-by-majority"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["board-appointed", "pay-authorized-by-majority"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the Board appointed them
met contains "appointed" if facts["board-appointed"] == true

# (b) a majority of the Board authorized their pay, if any
met contains "pay" if facts["pay-authorized-by-majority"] == true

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
#     appointed: "The Board appoints MLT’s employees and agents."
#     pay: "A majority of the Board authorizes what they are paid."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "Indemnifying someone"
# description: >-
#   Those who serve MLT in good faith are not left to bear the cost of being
#   sued for it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#indemnifying-someone"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "indemnifying-someone"
#     title: "Indemnifying someone"
#     comments: "file://./comments.md#indemnifying-someone"
#     kind: "permission"
#     topic: "money"
#     subject: "A Director, officer, employee or agent"
#     action: "be indemnified by MLT, against judgments, fines,
#       settlements and reasonable costs of being a party for serving it"
#     facts:
#       - id: "bad-faith-or-dishonesty"
#         type: "yes-no"
#         label: "what they did was in bad faith, or deliberately dishonest,
#           and material to the case"
#         negative: "they acted in good faith"
#       - id: "personal-gain"
#         type: "yes-no"
#         label: "they gained a profit or advantage they were not entitled to"
#         negative: "they gained nothing they were not entitled to"
#     requirements:
#       - id: "good-faith"
#         condition:
#           match: "all"
#           tests: [{fact: "bad-faith-or-dishonesty", is: false}]
#         reason: "Nobody is indemnified for bad faith
#           or deliberate dishonesty."
#       - id: "no-gain"
#         condition: {match: "all", tests: [{fact: "personal-gain", is: false}]}
#         reason: "Nobody is indemnified where they took what they were not
#           entitled to."
#     standard: "finances.fairgarden.org/policies/indemnification"
package handbook.mlt.policies["indemnifying-someone"]

import rego.v1

# METADATA
# title: "Indemnifying someone"
# description: >-
#   A Director, officer, employee or agent may be indemnified by MLT,
#   against judgments, fines, settlements and reasonable costs of being a party
#   for serving it only if all of these are true:
#
#   (a) they acted in good faith;
#
#   (b) they gained nothing they were not entitled to.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "bad-faith-or-dishonesty"
#     - "personal-gain"
#   standard: "finances.fairgarden.org/policies/indemnification"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# bad-faith-or-dishonesty: whether what they did was in bad faith,
# or deliberately dishonest, and material to the case; true or false
# personal-gain: whether they gained a profit or advantage they were not
# entitled to; true or false
told_fact("bad-faith-or-dishonesty") := input.facts["bad-faith-or-dishonesty"] if {
	is_boolean(input.facts["bad-faith-or-dishonesty"])
}

told_fact("personal-gain") := input.facts["personal-gain"] if is_boolean(input.facts["personal-gain"])

fact_pairs contains [id, value] if {
	some id in ["bad-faith-or-dishonesty", "personal-gain"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["bad-faith-or-dishonesty", "personal-gain"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they acted in good faith
met contains "good-faith" if facts["bad-faith-or-dishonesty"] == false

# (b) they gained nothing they were not entitled to
met contains "no-gain" if facts["personal-gain"] == false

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
#     "good-faith": "Nobody is indemnified for bad faith
#       or deliberate dishonesty."
#     "no-gain": "Nobody is indemnified where they took what they were not
#       entitled to."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

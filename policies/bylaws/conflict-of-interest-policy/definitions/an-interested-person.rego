# METADATA
# title: "An interested person"
# description: >-
#   MLT knows when someone deciding for it could gain from the decision.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-interested-person"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "an-interested-person"
#     title: "An interested person"
#     comments: "file://./comments.md#an-interested-person"
#     kind: "permission"
#     topic: "conduct"
#     subject: "Someone deciding for MLT"
#     verb: "is"
#     action: "free of any interest"
#     facts:
#       - id: "holds-a-governing-role"
#         type: "yes-no"
#         label: "they are a Director, a principal officer,
#           or on a committee with the Board’s powers"
#         negative: "they hold no such role"
#       - id: "financial-interest"
#         type: "yes-no"
#         label: "they have a financial interest in what is decided"
#         negative: "they have no financial interest in it"
#       - id: "family-of-an-official"
#         type: "yes-no"
#         label: "they are married or related to a New York City elected
#           official or their employee"
#         negative: "they are not related to an elected official"
#     requirements:
#       - id: "no-interest"
#         condition:
#           match: "all"
#           tests: [{fact: "financial-interest", is: false}]
#         unless:
#           match: "all"
#           tests: [{fact: "holds-a-governing-role", is: false}]
#         reason: "They have a financial interest in it, and must disclose it."
#       - id: "no-official"
#         condition:
#           match: "all"
#           tests: [{fact: "family-of-an-official", is: false}]
#         unless:
#           match: "all"
#           tests: [{fact: "holds-a-governing-role", is: false}]
#         reason: "They are family of an elected official,
#           and must disclose it."
#     standard: "procedure.fairgarden.org/policies/interested-persons"
package handbook.mlt.policies["an-interested-person"]

import rego.v1

# METADATA
# title: "An interested person"
# description: >-
#   Someone deciding for MLT is free of any interest only
#   if all of these are true:
#
#   (a) they have no financial interest in it, unless they hold no such role;
#
#   (b) they are not related to an elected official,
#   unless they hold no such role.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "holds-a-governing-role"
#     - "financial-interest"
#     - "family-of-an-official"
#   standard: "procedure.fairgarden.org/policies/interested-persons"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# holds-a-governing-role: whether they are a Director, a principal officer,
# or on a committee with the Board’s powers; true or false
# financial-interest: whether they have a financial interest in what is decided;
# true or false
# family-of-an-official: whether they are married
# or related to a New York City elected official or their employee;
# true or false
told_fact("holds-a-governing-role") := input.facts["holds-a-governing-role"] if {
	is_boolean(input.facts["holds-a-governing-role"])
}

told_fact("financial-interest") := input.facts["financial-interest"] if is_boolean(input.facts["financial-interest"])

told_fact("family-of-an-official") := input.facts["family-of-an-official"] if {
	is_boolean(input.facts["family-of-an-official"])
}

fact_pairs contains [id, value] if {
	some id in ["holds-a-governing-role", "financial-interest", "family-of-an-official"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["holds-a-governing-role", "financial-interest", "family-of-an-official"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they have no financial interest in it, unless they hold no such role
met contains "no-interest" if facts["financial-interest"] == false

# (b) they are not related to an elected official, unless they hold no such role
met contains "no-official" if facts["family-of-an-official"] == false

# When (a) is not asked.
waived contains "no-interest" if facts["holds-a-governing-role"] == false

# When (b) is not asked.
waived contains "no-official" if facts["holds-a-governing-role"] == false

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
#     "no-interest": "They have a financial interest in it,
#       and must disclose it."
#     "no-official": "They are family of an elected official,
#       and must disclose it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

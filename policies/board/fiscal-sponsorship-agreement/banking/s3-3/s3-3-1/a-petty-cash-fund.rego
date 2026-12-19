# METADATA
# title: "A petty cash fund"
# description: "A little cash for what cannot wait, and no more."
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-petty-cash-fund"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-petty-cash-fund"
#     title: "A petty cash fund"
#     comments: "file://./comments.md#a-petty-cash-fund"
#     kind: "permission"
#     topic: "money"
#     subject: "The garden"
#     action: "keep a petty cash fund"
#     facts:
#       - id: "petty-cash-approved"
#         type: "yes-no"
#         label: "MLT approved a petty cash fund for the garden"
#         negative: "MLT has not approved a petty cash fund for the garden"
#       - id: "fund-size"
#         type: "money"
#         label: "the size of the fund"
#       - id: "largest-fund"
#         type: "money"
#         label: "the largest fund MLT allows the garden,
#           which is $100 unless MLT sets another"
#     requirements:
#       - id: "approved"
#         condition:
#           match: "all"
#           tests: [{fact: "petty-cash-approved", is: true}]
#         reason: "Petty cash needs MLT’s approval."
#       - id: "small"
#         condition:
#           match: "all"
#           tests:
#             - fact: "fund-size"
#               compare: "at-most"
#               to: {fact: "largest-fund"}
#         reason: "The fund is no larger than MLT allows."
#     standard: "finances.fairgarden.org/policies/petty-cash-fund"
#     bindsFollowers: true
package handbook.mlt.policies["a-petty-cash-fund"]

import rego.v1

# METADATA
# title: "A petty cash fund"
# description: >-
#   The garden may keep a petty cash fund only if all of these are true:
#
#   (a) MLT approved a petty cash fund for the garden;
#
#   (b) the size of the fund is at most the largest fund MLT allows the garden,
#   which is $100 unless MLT sets another.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "petty-cash-approved"
#     - "fund-size"
#     - "largest-fund"
#   standard: "finances.fairgarden.org/policies/petty-cash-fund"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "finances.fairgarden.org/policies/petty-cash-fund"
#       - "a-petty-cash-fund"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# petty-cash-approved: whether MLT approved a petty cash fund for the garden;
# true or false
# fund-size: the size of the fund; an amount
# largest-fund: the largest fund MLT allows the garden,
# which is $100 unless MLT sets another; an amount
told_fact("petty-cash-approved") := input.facts["petty-cash-approved"] if is_boolean(input.facts["petty-cash-approved"])

told_fact("fund-size") := input.facts["fund-size"] if is_number(input.facts["fund-size"])

told_fact("largest-fund") := input.facts["largest-fund"] if is_number(input.facts["largest-fund"])

fact_pairs contains [id, value] if {
	some id in ["petty-cash-approved", "fund-size", "largest-fund"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["petty-cash-approved", "fund-size", "largest-fund"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT approved a petty cash fund for the garden
met contains "approved" if facts["petty-cash-approved"] == true

# (b) the size of the fund is at most the largest fund MLT allows the garden,
#     which is $100 unless MLT sets another
met contains "small" if facts["fund-size"] <= facts["largest-fund"]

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
#     approved: "Petty cash needs MLT’s approval."
#     small: "The fund is no larger than MLT allows."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

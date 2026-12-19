# METADATA
# title: "Depositing cash donations"
# description: >-
#   Cash is safest in the bank, and only money in MLT’s accounts can be
#   accounted for.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#depositing-cash-donations"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "depositing-cash-donations"
#     title: "Depositing cash donations"
#     comments: "file://./comments.md#depositing-cash-donations"
#     kind: "permission"
#     topic: "money"
#     subject: "A cash donation"
#     verb: "is"
#     action: "deposited in time"
#     facts:
#       - id: "days-since-received"
#         type: "number"
#         label: "the time between receiving it and depositing it"
#         unit: "days"
#       - id: "designated-account"
#         type: "yes-no"
#         label: "it went into the MLT account designated for the garden"
#         negative: "it went somewhere other than the MLT account designated for
#           the garden"
#     requirements:
#       - id: "forty-five-days"
#         condition:
#           match: "all"
#           tests:
#             - fact: "days-since-received"
#               compare: "at-most"
#               to: {number: 45}
#         reason: "Cash donations are deposited within 45 days of receipt."
#       - id: "right-account"
#         condition:
#           match: "all"
#           tests: [{fact: "designated-account", is: true}]
#         reason: "Cash donations go into the designated MLT account,
#           the garden’s sub-account or MLT’s main account."
#     standard: "donations.fairgarden.org/policies/cash-deposits"
#     bindsFollowers: true
package handbook.mlt.policies["depositing-cash-donations"]

import rego.v1

# METADATA
# title: "Depositing cash donations"
# description: >-
#   A cash donation is deposited in time only if all of these are true:
#
#   (a) the time between receiving it and depositing it is at most 45 days;
#
#   (b) it went into the MLT account designated for the garden.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "days-since-received"
#     - "designated-account"
#   standard: "donations.fairgarden.org/policies/cash-deposits"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "donations.fairgarden.org/policies/cash-deposits"
#       - "depositing-cash-donations"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# days-since-received: the time between receiving it and depositing it;
# a number of days
# designated-account: whether it went into the MLT account designated for the
# garden; true or false
told_fact("days-since-received") := input.facts["days-since-received"] if is_number(input.facts["days-since-received"])

told_fact("designated-account") := input.facts["designated-account"] if is_boolean(input.facts["designated-account"])

fact_pairs contains [id, value] if {
	some id in ["days-since-received", "designated-account"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["days-since-received", "designated-account"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) the time between receiving it and depositing it is at most 45 days
met contains "forty-five-days" if facts["days-since-received"] <= 45

# (b) it went into the MLT account designated for the garden
met contains "right-account" if facts["designated-account"] == true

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
#     "forty-five-days": "Cash donations are deposited within 45 days
#       of receipt."
#     "right-account": "Cash donations go into the designated MLT account,
#       the garden’s sub-account or MLT’s main account."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

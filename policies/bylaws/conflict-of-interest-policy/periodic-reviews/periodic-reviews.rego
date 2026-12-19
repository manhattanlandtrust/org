# METADATA
# title: "Periodic reviews"
# description: >-
#   MLT stays within its charitable purposes, and nothing it pays
#   or joins in risks its tax exemption.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#periodic-reviews"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "periodic-reviews"
#     title: "Periodic reviews"
#     comments: "file://./comments.md#periodic-reviews"
#     kind: "permission"
#     topic: "conduct"
#     subject: "A periodic review"
#     verb: "is"
#     action: "complete"
#     facts:
#       - id: "compensation-reviewed"
#         type: "yes-no"
#         label: "it asks whether pay and benefits are reasonable,
#           from survey information, and bargained at arm’s length"
#         negative: "it leaves out pay and benefits"
#       - id: "arrangements-reviewed"
#         type: "yes-no"
#         label: "it asks whether partnerships and arrangements follow MLT’s
#           policies, are recorded, are reasonable, further its purposes,
#           and give no improper benefit"
#         negative: "it leaves out partnerships and arrangements"
#     requirements:
#       - id: "pay"
#         condition:
#           match: "all"
#           tests: [{fact: "compensation-reviewed", is: true}]
#         reason: "Review whether pay and benefits are reasonable."
#       - id: "arrangements"
#         condition:
#           match: "all"
#           tests: [{fact: "arrangements-reviewed", is: true}]
#         reason: "Review partnerships and arrangements."
#     standard: "procedure.fairgarden.org/policies/periodic-reviews"
package handbook.mlt.policies["periodic-reviews"]

import rego.v1

# METADATA
# title: "Periodic reviews"
# description: >-
#   A periodic review is complete only if all of these are true:
#
#   (a) it asks whether pay and benefits are reasonable,
#   from survey information, and bargained at arm’s length;
#
#   (b) it asks whether partnerships and arrangements follow MLT’s policies,
#   are recorded, are reasonable, further its purposes,
#   and give no improper benefit.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "conduct"
#   facts:
#     - "compensation-reviewed"
#     - "arrangements-reviewed"
#   standard: "procedure.fairgarden.org/policies/periodic-reviews"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# compensation-reviewed: whether it asks whether pay
# and benefits are reasonable, from survey information,
# and bargained at arm’s length; true or false
# arrangements-reviewed: whether it asks whether partnerships
# and arrangements follow MLT’s policies, are recorded, are reasonable,
# further its purposes, and give no improper benefit; true or false
told_fact("compensation-reviewed") := input.facts["compensation-reviewed"] if {
	is_boolean(input.facts["compensation-reviewed"])
}

told_fact("arrangements-reviewed") := input.facts["arrangements-reviewed"] if {
	is_boolean(input.facts["arrangements-reviewed"])
}

fact_pairs contains [id, value] if {
	some id in ["compensation-reviewed", "arrangements-reviewed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["compensation-reviewed", "arrangements-reviewed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it asks whether pay and benefits are reasonable, from survey information,
#     and bargained at arm’s length
met contains "pay" if facts["compensation-reviewed"] == true

# (b) it asks whether partnerships and arrangements follow MLT’s policies,
#     are recorded, are reasonable, further its purposes,
#     and give no improper benefit
met contains "arrangements" if facts["arrangements-reviewed"] == true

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
#     pay: "Review whether pay and benefits are reasonable."
#     arrangements: "Review partnerships and arrangements."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

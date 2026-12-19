# METADATA
# title: "The garden indemnifying MLT"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-garden-indemnifying-mlt"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-garden-indemnifying-mlt"
#     title: "The garden indemnifying MLT"
#     comments: "file://./comments.md#the-garden-indemnifying-mlt"
#     kind: "permission"
#     topic: "money"
#     subject: "A claim against MLT"
#     action: "be indemnified by the garden"
#     facts:
#       - id: "willful-or-reckless"
#         type: "yes-no"
#         label: "it results from the garden’s willful violation of law,
#           or reckless conduct"
#         negative: "the garden did nothing willful or reckless"
#       - id: "insured"
#         type: "yes-no"
#         label: "MLT’s insurance covers it"
#         negative: "MLT’s insurance does not cover it"
#     requirements:
#       - id: "conduct"
#         condition:
#           match: "all"
#           tests: [{fact: "willful-or-reckless", is: true}]
#         reason: "Only for the garden’s willful violation of law
#           or reckless conduct."
#       - id: "uninsured"
#         condition: {match: "all", tests: [{fact: "insured", is: false}]}
#         reason: "Only where MLT’s insurance does not cover it."
#     bindsFollowers: true
package handbook.mlt.policies["the-garden-indemnifying-mlt"]

import rego.v1

# METADATA
# title: "The garden indemnifying MLT"
# description: >-
#   A claim against MLT may be indemnified by the garden only
#   if all of these are true:
#
#   (a) it results from the garden’s willful violation of law,
#   or reckless conduct;
#
#   (b) MLT’s insurance does not cover it.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "willful-or-reckless"
#     - "insured"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "the-garden-indemnifying-mlt"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# willful-or-reckless: whether it results from the garden’s willful violation of
# law, or reckless conduct; true or false
# insured: whether MLT’s insurance covers it; true or false
told_fact("willful-or-reckless") := input.facts["willful-or-reckless"] if is_boolean(input.facts["willful-or-reckless"])

told_fact("insured") := input.facts.insured if is_boolean(input.facts.insured)

fact_pairs contains [id, value] if {
	some id in ["willful-or-reckless", "insured"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["willful-or-reckless", "insured"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it results from the garden’s willful violation of law, or reckless conduct
met contains "conduct" if facts["willful-or-reckless"] == true

# (b) MLT’s insurance does not cover it
met contains "uninsured" if facts.insured == false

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
#     conduct: "Only for the garden’s willful violation of law
#       or reckless conduct."
#     uninsured: "Only where MLT’s insurance does not cover it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

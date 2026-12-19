# METADATA
# title: "MLT’s tax-exempt numbers"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlts-tax-exempt-numbers"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlts-tax-exempt-numbers"
#     title: "MLT’s tax-exempt numbers"
#     comments: "file://./comments.md#mlts-tax-exempt-numbers"
#     kind: "permission"
#     topic: "money"
#     subject: "Something the garden does"
#     verb: "is"
#     action: "allowed"
#     facts:
#       - id: "uses-mlt-numbers"
#         type: "yes-no"
#         label: "it uses MLT’s EIN or New York State sales tax
#           exemption number"
#         negative: "it uses neither MLT’s EIN nor its New York State sales tax
#           exemption number"
#     requirements:
#       - id: "never"
#         condition:
#           match: "all"
#           tests: [{fact: "uses-mlt-numbers", is: false}]
#         reason: "The Garden may not use MLT’s tax-exempt numbers under
#           any circumstances."
#     bindsFollowers: true
package handbook.mlt.policies["mlts-tax-exempt-numbers"]

import rego.v1

# METADATA
# title: "MLT’s tax-exempt numbers"
# description: >-
#   Something the garden does is allowed only if it uses neither MLT’s EIN
#   nor its New York State sales tax exemption number.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "uses-mlt-numbers"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "mlts-tax-exempt-numbers"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# uses-mlt-numbers: whether it uses MLT’s EIN or New York State sales tax
# exemption number; true or false
told_fact("uses-mlt-numbers") := input.facts["uses-mlt-numbers"] if is_boolean(input.facts["uses-mlt-numbers"])

fact_pairs contains ["uses-mlt-numbers", value] if value := told_fact("uses-mlt-numbers")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["uses-mlt-numbers"] if not "uses-mlt-numbers" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it uses neither MLT’s EIN nor its New York State sales tax
#     exemption number
met contains "never" if facts["uses-mlt-numbers"] == false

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
#     never: "The Garden may not use MLT’s tax-exempt numbers under
#       any circumstances."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

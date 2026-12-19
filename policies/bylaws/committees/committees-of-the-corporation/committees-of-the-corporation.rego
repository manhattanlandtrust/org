# METADATA
# title: "Committees of the Corporation"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#committees-of-the-corporation"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "committees-of-the-corporation"
#     title: "Committees of the Corporation"
#     comments: "file://./comments.md#committees-of-the-corporation"
#     kind: "permission"
#     topic: "officers"
#     subject: "A Committee of the Corporation"
#     action: "act"
#     facts:
#       - id: "acts-for-the-organization"
#         type: "yes-no"
#         label: "it would act on MLT’s behalf"
#         negative: "it only advises"
#     requirements:
#       - id: "advises"
#         condition:
#           match: "all"
#           tests: [{fact: "acts-for-the-organization", is: false}]
#         reason: "A Committee of the Corporation advises;
#           it never acts for MLT."
#     standard: "procedure.fairgarden.org/policies/advisory-committees"
#     covers: "committees"
package handbook.mlt.policies["committees-of-the-corporation"]

import rego.v1

# METADATA
# title: "Committees of the Corporation"
# description: "A Committee of the Corporation may act only if it only advises."
# entrypoint: true
# custom:
#   kind: permission
#   topic: "officers"
#   facts:
#     - "acts-for-the-organization"
#   standard: "procedure.fairgarden.org/policies/advisory-committees"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# acts-for-the-organization: whether it would act on MLT’s behalf; true or false
told_fact("acts-for-the-organization") := input.facts["acts-for-the-organization"] if {
	is_boolean(input.facts["acts-for-the-organization"])
}

fact_pairs contains ["acts-for-the-organization", value] if value := told_fact("acts-for-the-organization")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["acts-for-the-organization"] if not "acts-for-the-organization" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it only advises
met contains "advises" if facts["acts-for-the-organization"] == false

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
#     advises: "A Committee of the Corporation advises; it never acts for MLT."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "MLT’s purposes"
# description: >-
#   MLT does what it was formed for: looking after community gardens
#   and open spaces, and getting more of them.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlts-purposes"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlts-purposes"
#     title: "MLT’s purposes"
#     comments: "file://./comments.md#mlts-purposes"
#     kind: "permission"
#     topic: "other"
#     subject: "An activity of MLT’s"
#     verb: "is"
#     action: "within its purposes"
#     facts:
#       - id: "purpose"
#         type: "choice"
#         label: "what the activity is for"
#         choices:
#           - id: "stewardship"
#             label: "stewardship, development, preservation
#               or improvement of community gardens and open spaces"
#           - id: "acquiring"
#             label: "acquiring more open space, by purchase or donation"
#           - id: "educating"
#             label: "educating New York City residents about the benefits of
#               community gardens"
#           - id: "benefits"
#             label: "the recreational, horticultural, economic,
#               environmental and health benefits of gardens and open spaces"
#           - id: "other"
#             label: "something else"
#     requirements:
#       - id: "a-purpose"
#         condition:
#           match: "all"
#           tests:
#             - fact: "purpose"
#               among: ["stewardship", "acquiring", "educating", "benefits"]
#         reason: "MLT does only what its purposes are."
#     standard: "procedure.fairgarden.org/policies/mission"
#     covers: "name-and-purpose"
package handbook.mlt.policies["mlts-purposes"]

import rego.v1

# METADATA
# title: "MLT’s purposes"
# description: >-
#   An activity of MLT’s is within its purposes only
#   if what the activity is for is stewardship, development,
#   preservation or improvement of community gardens and open spaces,
#   acquiring more open space, by purchase or donation,
#   educating New York City residents about the benefits of community gardens,
#   or the recreational, horticultural, economic,
#   environmental and health benefits of gardens and open spaces.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "purpose"
#   standard: "procedure.fairgarden.org/policies/mission"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# purpose: what the activity is for; one of stewardship, acquiring, educating,
# benefits, other
told_fact("purpose") := input.facts.purpose if {
	is_string(input.facts.purpose)
	input.facts.purpose in {"stewardship", "acquiring", "educating", "benefits", "other"}
}

fact_pairs contains ["purpose", value] if value := told_fact("purpose")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["purpose"] if not "purpose" in told

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) what the activity is for is stewardship, development,
#     preservation or improvement of community gardens and open spaces,
#     acquiring more open space, by purchase or donation,
#     educating New York City residents about the benefits of community gardens,
#     or the recreational, horticultural, economic,
#     environmental and health benefits of gardens and open spaces
met contains "a-purpose" if facts.purpose in {"stewardship", "acquiring", "educating", "benefits"}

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
#   reason_words: {"a-purpose": "MLT does only what its purposes are."}
reason_words := said.custom.reason_words if said := rego.metadata.rule()

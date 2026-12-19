# METADATA
# title: "MLT as fiscal sponsor"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlt-as-fiscal-sponsor"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlt-as-fiscal-sponsor"
#     title: "MLT as fiscal sponsor"
#     comments: "file://./comments.md#mlt-as-fiscal-sponsor"
#     kind: "permission"
#     topic: "money"
#     subject: "MLT"
#     action: "sponsor a garden"
#     facts:
#       - id: "recognized-501c3"
#         type: "yes-no"
#         label: "MLT is recognized under Section 501(c)(3)"
#         negative: "MLT is not recognized under Section 501(c)(3)"
#       - id: "within-mission"
#         type: "yes-no"
#         label: "the garden preserves, develops or improves a community garden
#           or open space"
#         negative: "the garden’s work is outside MLT’s mission"
#     requirements:
#       - id: "exempt"
#         condition:
#           match: "all"
#           tests: [{fact: "recognized-501c3", is: true}]
#         reason: "MLT sponsors as a 501(c)(3) organization."
#       - id: "mission"
#         condition: {match: "all", tests: [{fact: "within-mission", is: true}]}
#         reason: "Its mission is community gardens and open spaces."
#     bindsFollowers: true
package handbook.mlt.policies["mlt-as-fiscal-sponsor"]

import rego.v1

# METADATA
# title: "MLT as fiscal sponsor"
# description: >-
#   MLT may sponsor a garden only if all of these are true:
#
#   (a) MLT is recognized under Section 501(c)(3);
#
#   (b) the garden preserves, develops or improves a community garden
#   or open space.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "recognized-501c3"
#     - "within-mission"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "mlt-as-fiscal-sponsor"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# recognized-501c3: whether MLT is recognized under Section 501(c)(3);
# true or false
# within-mission: whether the garden preserves, develops
# or improves a community garden or open space; true or false
told_fact("recognized-501c3") := input.facts["recognized-501c3"] if is_boolean(input.facts["recognized-501c3"])

told_fact("within-mission") := input.facts["within-mission"] if is_boolean(input.facts["within-mission"])

fact_pairs contains [id, value] if {
	some id in ["recognized-501c3", "within-mission"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["recognized-501c3", "within-mission"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT is recognized under Section 501(c)(3)
met contains "exempt" if facts["recognized-501c3"] == true

# (b) the garden preserves, develops or improves a community garden
#     or open space
met contains "mission" if facts["within-mission"] == true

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
#     exempt: "MLT sponsors as a 501(c)(3) organization."
#     mission: "Its mission is community gardens and open spaces."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

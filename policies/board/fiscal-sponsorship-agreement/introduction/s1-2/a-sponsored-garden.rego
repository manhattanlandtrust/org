# METADATA
# title: "A garden MLT sponsors"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#a-garden-mlt-sponsors"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "a-sponsored-garden"
#     title: "A garden MLT sponsors"
#     comments: "file://./comments.md#a-garden-mlt-sponsors"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden"
#     action: "be sponsored under this Agreement"
#     facts:
#       - id: "unincorporated"
#         type: "yes-no"
#         label: "it is unincorporated"
#         negative: "it is incorporated"
#       - id: "volunteer-run"
#         type: "yes-no"
#         label: "volunteers run it for the benefit of the local community"
#         negative: "it is not run by volunteers for the community"
#     requirements:
#       - id: "unincorporated"
#         condition: {match: "all", tests: [{fact: "unincorporated", is: true}]}
#         reason: "This Agreement is for an unincorporated community garden."
#       - id: "volunteers"
#         condition: {match: "all", tests: [{fact: "volunteer-run", is: true}]}
#         reason: "It is operated by volunteers for the local community."
#     bindsFollowers: true
package handbook.mlt.policies["a-sponsored-garden"]

import rego.v1

# METADATA
# title: "A garden MLT sponsors"
# description: >-
#   A garden may be sponsored under this Agreement only
#   if all of these are true:
#
#   (a) it is unincorporated;
#
#   (b) volunteers run it for the benefit of the local community.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "unincorporated"
#     - "volunteer-run"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "a-sponsored-garden"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# unincorporated: whether it is unincorporated; true or false
# volunteer-run: whether volunteers run it for the benefit of the local
# community; true or false
told_fact("unincorporated") := input.facts.unincorporated if is_boolean(input.facts.unincorporated)

told_fact("volunteer-run") := input.facts["volunteer-run"] if is_boolean(input.facts["volunteer-run"])

fact_pairs contains [id, value] if {
	some id in ["unincorporated", "volunteer-run"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["unincorporated", "volunteer-run"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is unincorporated
met contains "unincorporated" if facts.unincorporated == true

# (b) volunteers run it for the benefit of the local community
met contains "volunteers" if facts["volunteer-run"] == true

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
#     unincorporated: "This Agreement is for an unincorporated
#       community garden."
#     volunteers: "It is operated by volunteers for the local community."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

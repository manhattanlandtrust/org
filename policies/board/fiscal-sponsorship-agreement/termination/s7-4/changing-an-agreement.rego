# METADATA
# title: "Changing an agreement"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#changing-an-agreement"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "changing-an-agreement"
#     title: "Changing an agreement"
#     comments: "file://./comments.md#changing-an-agreement"
#     kind: "permission"
#     topic: "other"
#     subject: "A change to the License or Fiscal Sponsorship Agreement"
#     verb: "is"
#     action: "in effect"
#     facts:
#       - id: "in-writing"
#         type: "yes-no"
#         label: "it is in writing"
#         negative: "it is not in writing"
#       - id: "signed-by-both"
#         type: "yes-no"
#         label: "both MLT and the garden signed it"
#         negative: "not both signed it"
#     requirements:
#       - id: "written"
#         condition: {match: "all", tests: [{fact: "in-writing", is: true}]}
#         reason: "A change is in writing."
#       - id: "signed"
#         condition: {match: "all", tests: [{fact: "signed-by-both", is: true}]}
#         unless: {match: "all", tests: [{fact: "in-writing", is: false}]}
#         reason: "Both sides sign it."
#     standard: "procedure.fairgarden.org/policies/agreement-changes"
#     bindsFollowers: true
package handbook.mlt.policies["changing-an-agreement"]

import rego.v1

# METADATA
# title: "Changing an agreement"
# description: >-
#   A change to the License or Fiscal Sponsorship Agreement is in effect only
#   if all of these are true:
#
#   (a) it is in writing;
#
#   (b) both MLT and the garden signed it, unless it is not in writing.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "other"
#   facts:
#     - "in-writing"
#     - "signed-by-both"
#   standard: "procedure.fairgarden.org/policies/agreement-changes"
#   clause_of:
#     "finances.fairgarden.org/policies/fiscal-sponsorship-agreement":
#       - "procedure.fairgarden.org/policies/agreement-changes"
#       - "changing-an-agreement"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# in-writing: whether it is in writing; true or false
# signed-by-both: whether both MLT and the garden signed it; true or false
told_fact("in-writing") := input.facts["in-writing"] if is_boolean(input.facts["in-writing"])

told_fact("signed-by-both") := input.facts["signed-by-both"] if is_boolean(input.facts["signed-by-both"])

fact_pairs contains [id, value] if {
	some id in ["in-writing", "signed-by-both"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["in-writing", "signed-by-both"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) it is in writing
met contains "written" if facts["in-writing"] == true

# (b) both MLT and the garden signed it, unless it is not in writing
met contains "signed" if facts["signed-by-both"] == true

# When (b) is not asked.
waived contains "signed" if facts["in-writing"] == false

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
#     written: "A change is in writing."
#     signed: "Both sides sign it."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

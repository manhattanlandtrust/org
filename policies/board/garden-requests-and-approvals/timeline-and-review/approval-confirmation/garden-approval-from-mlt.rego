# METADATA
# title: "An approval from MLT"
# description: >-
#   What MLT approved is what goes ahead: a request that grows is asked again.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#an-approval-from-mlt"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-approval-from-mlt"
#     title: "An approval from MLT"
#     comments: "file://./comments.md#an-approval-from-mlt"
#     kind: "permission"
#     topic: "money"
#     subject: "An approval from MLT"
#     verb: "is"
#     action: "in effect"
#     facts:
#       - id: "confirmed-in-writing"
#         type: "yes-no"
#         label: "MLT confirmed it in writing, by email or otherwise"
#         negative: "MLT has not confirmed it in writing"
#       - id: "changed-since"
#         type: "yes-no"
#         label: "its scope or cost has changed significantly since"
#         negative: "its scope and cost are as approved"
#     requirements:
#       - id: "in-writing"
#         condition:
#           match: "all"
#           tests: [{fact: "confirmed-in-writing", is: true}]
#         reason: "An approval counts only once MLT confirms it in writing;
#           email will do."
#       - id: "unchanged"
#         condition: {match: "all", tests: [{fact: "changed-since", is: false}]}
#         reason: "Its scope or cost has changed significantly:
#           tell MLT, and ask again."
#     standard: "finances.fairgarden.org/policies/approvals"
#     bindsFollowers: true
package handbook.mlt.policies["garden-approval-from-mlt"]

import rego.v1

# METADATA
# title: "An approval from MLT"
# description: >-
#   An approval from MLT is in effect only if all of these are true:
#
#   (a) MLT confirmed it in writing, by email or otherwise;
#
#   (b) its scope and cost are as approved.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "confirmed-in-writing"
#     - "changed-since"
#   standard: "finances.fairgarden.org/policies/approvals"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# confirmed-in-writing: whether MLT confirmed it in writing,
# by email or otherwise; true or false
# changed-since: whether its scope or cost has changed significantly since;
# true or false
told_fact("confirmed-in-writing") := input.facts["confirmed-in-writing"] if {
	is_boolean(input.facts["confirmed-in-writing"])
}

told_fact("changed-since") := input.facts["changed-since"] if is_boolean(input.facts["changed-since"])

fact_pairs contains [id, value] if {
	some id in ["confirmed-in-writing", "changed-since"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["confirmed-in-writing", "changed-since"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) MLT confirmed it in writing, by email or otherwise
met contains "in-writing" if facts["confirmed-in-writing"] == true

# (b) its scope and cost are as approved
met contains "unchanged" if facts["changed-since"] == false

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
#     "in-writing": "An approval counts only once MLT confirms it in writing;
#       email will do."
#     unchanged: "Its scope or cost has changed significantly:
#       tell MLT, and ask again."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

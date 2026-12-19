# METADATA
# title: "Monitoring a budget"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#monitoring-a-budget"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-monitoring-a-budget"
#     title: "Monitoring a budget"
#     comments: "file://./comments.md#monitoring-a-budget"
#     kind: "permission"
#     topic: "money"
#     subject: "A budget during the year"
#     verb: "is"
#     action: "kept to"
#     facts:
#       - id: "tracked"
#         type: "yes-no"
#         label: "spending and income are tracked against it"
#         negative: "nobody tracks it"
#       - id: "changes-approved"
#         type: "yes-no"
#         label: "changes are documented and approved under the
#           garden’s procedures"
#         negative: "it was changed without approval"
#     requirements:
#       - id: "tracked"
#         condition: {match: "all", tests: [{fact: "tracked", is: true}]}
#         reason: "Track actuals against it."
#       - id: "changes-approved"
#         condition:
#           match: "all"
#           tests: [{fact: "changes-approved", is: true}]
#         reason: "Document and approve changes."
#     bindsFollowers: true
package handbook.mlt.policies["garden-monitoring-a-budget"]

import rego.v1

# METADATA
# title: "Monitoring a budget"
# description: >-
#   A budget during the year is kept to only if all of these are true:
#
#   (a) spending and income are tracked against it;
#
#   (b) changes are documented and approved under the garden’s procedures.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "tracked"
#     - "changes-approved"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# tracked: whether spending and income are tracked against it; true or false
# changes-approved: whether changes are documented
# and approved under the garden’s procedures; true or false
told_fact("tracked") := input.facts.tracked if is_boolean(input.facts.tracked)

told_fact("changes-approved") := input.facts["changes-approved"] if is_boolean(input.facts["changes-approved"])

fact_pairs contains [id, value] if {
	some id in ["tracked", "changes-approved"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["tracked", "changes-approved"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) spending and income are tracked against it
met contains "tracked" if facts.tracked == true

# (b) changes are documented and approved under the garden’s procedures
met contains "changes-approved" if facts["changes-approved"] == true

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
#     tracked: "Track actuals against it."
#     "changes-approved": "Document and approve changes."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

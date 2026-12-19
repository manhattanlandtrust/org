# METADATA
# title: "Reporting well"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#reporting-well"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-reporting-well"
#     title: "Reporting well"
#     comments: "file://./comments.md#reporting-well"
#     kind: "permission"
#     topic: "money"
#     subject: "A garden’s records"
#     verb: "are"
#     action: "kept well"
#     facts:
#       - id: "daily-records"
#         type: "yes-no"
#         label: "income and expenses are recorded as they occur"
#         negative: "they are written up later from memory"
#       - id: "reconciled"
#         type: "yes-no"
#         label: "records are reconciled with the ledgers and what MLT sees"
#         negative: "they do not match"
#       - id: "discrepancies-noted"
#         type: "yes-no"
#         label: "unusual transactions are explained in the report"
#         negative: "an unusual one is unexplained"
#     requirements:
#       - id: "daily-records"
#         condition: {match: "all", tests: [{fact: "daily-records", is: true}]}
#         reason: "Keep daily records."
#       - id: "reconciled"
#         condition: {match: "all", tests: [{fact: "reconciled", is: true}]}
#         reason: "Reconcile regularly."
#       - id: "discrepancies-noted"
#         condition:
#           match: "all"
#           tests: [{fact: "discrepancies-noted", is: true}]
#         reason: "Document anything unusual."
#     bindsFollowers: true
package handbook.mlt.policies["garden-reporting-well"]

import rego.v1

# METADATA
# title: "Reporting well"
# description: >-
#   A garden’s records are kept well only if all of these are true:
#
#   (a) income and expenses are recorded as they occur;
#
#   (b) records are reconciled with the ledgers and what MLT sees;
#
#   (c) unusual transactions are explained in the report.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "daily-records"
#     - "reconciled"
#     - "discrepancies-noted"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# daily-records: whether income and expenses are recorded as they occur;
# true or false
# reconciled: whether records are reconciled with the ledgers and what MLT sees;
# true or false
# discrepancies-noted: whether unusual transactions are explained in the report;
# true or false
told_fact("daily-records") := input.facts["daily-records"] if is_boolean(input.facts["daily-records"])

told_fact("reconciled") := input.facts.reconciled if is_boolean(input.facts.reconciled)

told_fact("discrepancies-noted") := input.facts["discrepancies-noted"] if is_boolean(input.facts["discrepancies-noted"])

fact_pairs contains [id, value] if {
	some id in ["daily-records", "reconciled", "discrepancies-noted"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["daily-records", "reconciled", "discrepancies-noted"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) income and expenses are recorded as they occur
met contains "daily-records" if facts["daily-records"] == true

# (b) records are reconciled with the ledgers and what MLT sees
met contains "reconciled" if facts.reconciled == true

# (c) unusual transactions are explained in the report
met contains "discrepancies-noted" if facts["discrepancies-noted"] == true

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
#     "daily-records": "Keep daily records."
#     reconciled: "Reconcile regularly."
#     "discrepancies-noted": "Document anything unusual."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

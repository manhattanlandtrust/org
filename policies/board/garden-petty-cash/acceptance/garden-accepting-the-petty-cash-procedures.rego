# METADATA
# title: "Accepting the petty cash procedures"
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#accepting-the-petty-cash-procedures"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "garden-accepting-the-petty-cash-procedures"
#     title: "Accepting the petty cash procedures"
#     comments: "file://./comments.md#accepting-the-petty-cash-procedures"
#     kind: "permission"
#     topic: "money"
#     subject: "A custodian"
#     verb: "is"
#     action: "bound by these procedures and fully liable to MLT for
#       any discrepancy"
#     facts:
#       - id: "used-fund"
#         type: "yes-no"
#         label: "they have used the petty cash fund"
#         negative: "they have not used the petty cash fund"
#       - id: "signed"
#         type: "yes-no"
#         label: "they signed the acknowledgment"
#         negative: "they have not signed it"
#     requirements:
#       - id: "accepted"
#         condition:
#           match: "any"
#           tests: [{fact: "used-fund", is: true}, {fact: "signed", is: true}]
#         reason: "Using the fund, or signing for it,
#           is accepting these procedures."
#     bindsFollowers: true
package handbook.mlt.policies["garden-accepting-the-petty-cash-procedures"]

import rego.v1

# METADATA
# title: "Accepting the petty cash procedures"
# description: >-
#   A custodian is bound by these procedures and fully liable to MLT for any
#   discrepancy only if at least one of these is true:
#     (i) they have used the petty cash fund;
#     (ii) they signed the acknowledgment.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "money"
#   facts:
#     - "used-fund"
#     - "signed"
#   binds_followers: true
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# used-fund: whether they have used the petty cash fund; true or false
# signed: whether they signed the acknowledgment; true or false
told_fact("used-fund") := input.facts["used-fund"] if is_boolean(input.facts["used-fund"])

told_fact("signed") := input.facts.signed if is_boolean(input.facts.signed)

fact_pairs contains [id, value] if {
	some id in ["used-fund", "signed"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id | some id in ["used-fund", "signed"]; not id in told]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) at least one of these is true:
#       (i) they have used the petty cash fund;
#       (ii) they signed the acknowledgment
met contains "accepted" if facts["used-fund"] == true

met contains "accepted" if facts.signed == true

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
#     accepted: "Using the fund, or signing for it,
#       is accepting these procedures."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

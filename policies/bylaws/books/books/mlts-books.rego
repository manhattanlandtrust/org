# METADATA
# title: "MLT’s books"
# description: >-
#   Anyone with a right to can see what MLT is, what it decided,
#   and who decided it.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#mlts-books"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "mlts-books"
#     title: "MLT’s books"
#     comments: "file://./comments.md#mlts-books"
#     kind: "permission"
#     topic: "records"
#     subject: "MLT’s books"
#     verb: "are"
#     action: "complete"
#     facts:
#       - id: "has-certificate"
#         type: "yes-no"
#         label: "they have the Certificate of Incorporation"
#         negative: "the Certificate of Incorporation is missing"
#       - id: "has-bylaws"
#         type: "yes-no"
#         label: "they have these bylaws"
#         negative: "the bylaws are missing"
#       - id: "has-policies"
#         type: "yes-no"
#         label: "they have every policy and rule the Members
#           or the Board adopted"
#         negative: "some adopted policies are missing"
#       - id: "has-minutes"
#         type: "yes-no"
#         label: "they have the minutes of every meeting of the Members,
#           the Board and committees"
#         negative: "some minutes are missing"
#       - id: "has-contact-lists"
#         type: "yes-no"
#         label: "they have the names and contacts of each Director, Gardener,
#           Representative and Alternate"
#         negative: "the contact lists are missing"
#     requirements:
#       - id: "certificate"
#         condition:
#           match: "all"
#           tests: [{fact: "has-certificate", is: true}]
#         reason: "Keep the Certificate of Incorporation."
#       - id: "bylaws"
#         condition: {match: "all", tests: [{fact: "has-bylaws", is: true}]}
#         reason: "Keep the bylaws."
#       - id: "policies"
#         condition: {match: "all", tests: [{fact: "has-policies", is: true}]}
#         reason: "Keep every policy and rule adopted."
#       - id: "minutes"
#         condition: {match: "all", tests: [{fact: "has-minutes", is: true}]}
#         reason: "Keep the minutes of every meeting."
#       - id: "contacts"
#         condition:
#           match: "all"
#           tests: [{fact: "has-contact-lists", is: true}]
#         reason: "Keep everyone’s names and contacts."
#     standard: "documents.fairgarden.org/policies/records"
package handbook.mlt.policies["mlts-books"]

import rego.v1

# METADATA
# title: "MLT’s books"
# description: >-
#   MLT’s books are complete only if all of these are true:
#
#   (a) they have the Certificate of Incorporation;
#
#   (b) they have these bylaws;
#
#   (c) they have every policy and rule the Members or the Board adopted;
#
#   (d) they have the minutes of every meeting of the Members,
#   the Board and committees;
#
#   (e) they have the names and contacts of each Director, Gardener,
#   Representative and Alternate.
# entrypoint: true
# custom:
#   kind: permission
#   topic: "records"
#   facts:
#     - "has-certificate"
#     - "has-bylaws"
#     - "has-policies"
#     - "has-minutes"
#     - "has-contact-lists"
#   standard: "documents.fairgarden.org/policies/records"
decision := {"allow": allow, "reasons": reasons, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# has-certificate: whether they have the Certificate of Incorporation;
# true or false
# has-bylaws: whether they have these bylaws; true or false
# has-policies: whether they have every policy and rule the Members
# or the Board adopted; true or false
# has-minutes: whether they have the minutes of every meeting of the Members,
# the Board and committees; true or false
# has-contact-lists: whether they have the names and contacts of each Director,
# Gardener, Representative and Alternate; true or false
told_fact("has-certificate") := input.facts["has-certificate"] if is_boolean(input.facts["has-certificate"])

told_fact("has-bylaws") := input.facts["has-bylaws"] if is_boolean(input.facts["has-bylaws"])

told_fact("has-policies") := input.facts["has-policies"] if is_boolean(input.facts["has-policies"])

told_fact("has-minutes") := input.facts["has-minutes"] if is_boolean(input.facts["has-minutes"])

told_fact("has-contact-lists") := input.facts["has-contact-lists"] if is_boolean(input.facts["has-contact-lists"])

fact_pairs contains [id, value] if {
	some id in ["has-certificate", "has-bylaws", "has-policies", "has-minutes", "has-contact-lists"]
	value := told_fact(id)
}

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
missing := [id |
	some id in ["has-certificate", "has-bylaws", "has-policies", "has-minutes", "has-contact-lists"]
	not id in told
]

default allow := false

# Yes only when every fact is known and no requirement stands in the way.
allow if {
	count(missing) == 0
	count(reasons) == 0
}

# (a) they have the Certificate of Incorporation
met contains "certificate" if facts["has-certificate"] == true

# (b) they have these bylaws
met contains "bylaws" if facts["has-bylaws"] == true

# (c) they have every policy and rule the Members or the Board adopted
met contains "policies" if facts["has-policies"] == true

# (d) they have the minutes of every meeting of the Members,
#     the Board and committees
met contains "minutes" if facts["has-minutes"] == true

# (e) they have the names and contacts of each Director, Gardener,
#     Representative and Alternate
met contains "contacts" if facts["has-contact-lists"] == true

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
#     certificate: "Keep the Certificate of Incorporation."
#     bylaws: "Keep the bylaws."
#     policies: "Keep every policy and rule adopted."
#     minutes: "Keep the minutes of every meeting."
#     contacts: "Keep everyone’s names and contacts."
reason_words := said.custom.reason_words if said := rego.metadata.rule()

# METADATA
# title: "Which document governs"
# description: >-
#   Where two of MLT’s documents say different things,
#   everyone knows which to follow.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#which-document-governs"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "which-document-governs"
#     title: "Which document governs"
#     comments: "file://./comments.md#which-document-governs"
#     kind: "choice"
#     topic: "other"
#     lead: "Where two documents differ, what governs is"
#     facts:
#       - id: "conflict"
#         type: "choice"
#         label: "the pair of documents that differ"
#         choices:
#           - id: "certificate-and-bylaws"
#             label: "the Certificate of Incorporation and the bylaws"
#           - id: "license-and-fsa-on-land"
#             label: "the License Agreement and the Fiscal Sponsorship
#               Agreement, on land use or membership"
#           - id: "fsa-and-a-policy"
#             label: "the Fiscal Sponsorship Agreement and a financial policy"
#           - id: "petty-cash-and-a-garden"
#             label: "MLT’s petty cash procedures and a garden’s own"
#     outcomes:
#       - {id: "certificate", label: "the Certificate of Incorporation"}
#       - {id: "license", label: "the License Agreement"}
#       - {id: "fsa", label: "the Fiscal Sponsorship Agreement"}
#       - {id: "mlt-document", label: "MLT’s own procedures document"}
#     cases:
#       - id: "certificate"
#         condition:
#           match: "all"
#           tests: [{fact: "conflict", among: ["certificate-and-bylaws"]}]
#         outcome: "certificate"
#       - id: "land"
#         condition:
#           match: "all"
#           tests: [{fact: "conflict", among: ["license-and-fsa-on-land"]}]
#         outcome: "license"
#       - id: "fsa"
#         condition:
#           match: "all"
#           tests: [{fact: "conflict", among: ["fsa-and-a-policy"]}]
#         outcome: "fsa"
#     otherwise: "mlt-document"
#     standard: "procedure.fairgarden.org/policies/precedence"
package handbook.mlt.policies["which-document-governs"]

import rego.v1

# METADATA
# title: "Which document governs"
# description: >-
#   Where two documents differ, what governs is the first of these that applies:
#
#   (a) the Certificate of Incorporation, if the pair of documents
#   that differ is the Certificate of Incorporation and the bylaws;
#
#   (b) the License Agreement, if the pair of documents
#   that differ is the License Agreement and the Fiscal Sponsorship Agreement,
#   on land use or membership;
#
#   (c) the Fiscal Sponsorship Agreement, if the pair of documents
#   that differ is the Fiscal Sponsorship Agreement and a financial policy;
#
#   (d) MLT’s own procedures document, in any other case.
# entrypoint: true
# custom:
#   kind: choice
#   topic: "other"
#   facts:
#     - "conflict"
#   standard: "procedure.fairgarden.org/policies/precedence"
decision := {"outcome": outcome, "label": label, "missing": missing}

# What it was told, each fact only in a form it can use:
# true or false for a yes or no, a number for a number or an amount,
# and one of the choices for a choice. Anything else is as good as not told.
# conflict: the pair of documents that differ; one of certificate-and-bylaws,
# license-and-fsa-on-land, fsa-and-a-policy, petty-cash-and-a-garden
told_fact("conflict") := input.facts.conflict if {
	is_string(input.facts.conflict)
	input.facts.conflict in {
		"certificate-and-bylaws",
		"license-and-fsa-on-land",
		"fsa-and-a-policy",
		"petty-cash-and-a-garden",
	}
}

fact_pairs contains ["conflict", value] if value := told_fact("conflict")

facts[id] := value if some [id, value] in fact_pairs

told := object.keys(facts)

# Facts it was not told, or not in a form it can use.
# With any of them, the answer is no.
default missing := []

missing := ["conflict"] if not "conflict" in told

# (a) the Certificate of Incorporation, if the pair of documents
#     that differ is the Certificate of Incorporation and the bylaws
fits contains "certificate" if facts.conflict == "certificate-and-bylaws"

# (b) the License Agreement, if the pair of documents
#     that differ is the License Agreement and the Fiscal Sponsorship Agreement,
#     on land use or membership
fits contains "land" if facts.conflict == "license-and-fsa-on-land"

# (c) the Fiscal Sponsorship Agreement, if the pair of documents
#     that differ is the Fiscal Sponsorship Agreement and a financial policy
fits contains "fsa" if facts.conflict == "fsa-and-a-policy"

default first_fit := "mlt-document"

# The first case that fits is the answer, and otherwise the last.
first_fit := "certificate" if {
	"certificate" in fits
} else := "license" if {
	"land" in fits
} else := "fsa" if {
	"fsa" in fits
}

default outcome := null

# No answer while a fact is missing.
outcome := first_fit if count(missing) == 0

default label := null

label := labels[outcome]

# What each outcome is called.
labels := {
	"certificate": "the Certificate of Incorporation",
	"license": "the License Agreement",
	"fsa": "the Fiscal Sponsorship Agreement",
	"mlt-document": "MLT’s own procedures document",
}

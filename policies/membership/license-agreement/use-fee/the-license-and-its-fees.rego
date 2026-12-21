# METADATA
# title: "The license and its fees"
# description: >-
#   A garden group looks after land MLT owns and keeps it public.
#   The license says so, and the fees help MLT keep the land protected
#   and insured.
# related_resources:
#   - ref: "file://./page.md"
#     description: "The words it is read from, as adopted: binding"
#   - ref: "file://./comments.md#the-license-and-its-fees"
#     description: "How it reads them, and why: not binding"
# custom:
#   policy:
#     id: "the-license-and-its-fees"
#     title: "The license and its fees"
#     comments: "file://./comments.md#the-license-and-its-fees"
#     kind: "statement"
#     topic: "money"
#     terms:
#       - id: "signing-fee"
#         label: "What a group pays when it signs"
#         type: "money"
#         value: 10
#       - id: "annual-fee"
#         label: "The least a group pays each year"
#         type: "money"
#         value: 100
#       - id: "years"
#         label: "How long a license lasts"
#         type: "number"
#         value: 2
#         unit: "years"
#       - id: "renewal-notice"
#         label: "How long before the end a renewal is sent"
#         type: "number"
#         value: 60
#         unit: "days"
#     standard: "membership.fairgarden.org/policies/dues"
#     bindsFollowers: true
package handbook.mlt.policies["the-license-and-its-fees"]

import rego.v1

# METADATA
# title: "The license and its fees"
# description: >-
#   MLT licenses each Member Garden’s land to the garden group that runs it,
#   for its members, their guests and the public, as a community garden.
#   The group takes the garden as it is. It pays MLT $10
#   when it signs the license, and at least $100 a year in membership fees,
#   by May 31. A license lasts 2 years, to the end date it names,
#   and may be renewed: a group offered a renewal is sent the new license at
#   least 60 days before the old one ends.
# entrypoint: true
# custom:
#   kind: statement
#   topic: "money"
#   terms:
#     - "signing-fee"
#     - "annual-fee"
#     - "years"
#     - "renewal-notice"
#   standard: "membership.fairgarden.org/policies/dues"
#   clause_of:
#     "membership.fairgarden.org/policies/member-agreement":
#       - "membership.fairgarden.org/policies/dues"
#       - "the-license-and-its-fees"
#   binds_followers: true
decision := {"statement": statement, "terms": terms}

# What it says, in words.
# METADATA
# description: >-
#   MLT licenses each Member Garden’s land to the garden group that runs it,
#   for its members, their guests and the public, as a community garden.
#   The group takes the garden as it is. It pays MLT $10
#   when it signs the license, and at least $100 a year in membership fees,
#   by May 31. A license lasts 2 years, to the end date it names,
#   and may be renewed: a group offered a renewal is sent the new license at
#   least 60 days before the old one ends.
statement := said.description if said := rego.metadata.rule()

# What it settles.
terms := {
	# What a group pays when it signs
	"signing-fee": 10,
	# The least a group pays each year
	"annual-fee": 100,
	# How long a license lasts
	"years": 2,
	# How long before the end a renewal is sent
	"renewal-notice": 60,
}

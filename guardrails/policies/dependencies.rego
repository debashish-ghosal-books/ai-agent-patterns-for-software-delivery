# Dependency change rules: a Policy Gate (P8) that checks every version change
# an agent proposes against the allowed upgrade range, license and provenance.
package deps.upgrade

# Input, built by plain automation from the lockfile diff and the SBOM:
# {
#   "changes": [{
#     "name": "example-lib", "from": "2.4.1", "to": "2.4.3",
#     "license": "Apache-2.0", "provenance_verified": true
#   }]
# }

allowed_licenses := {"Apache-2.0", "MIT", "BSD-2-Clause", "BSD-3-Clause", "ISC"}

major(v) := to_number(split(v, ".")[0])

deny contains msg if {
	some c in input.changes
	not semver.is_valid(c.to)
	msg := sprintf("%s: target version %q is not a valid semantic version", [c.name, c.to])
}

deny contains msg if {
	some c in input.changes
	semver.is_valid(c.from)
	semver.is_valid(c.to)
	semver.compare(c.to, c.from) < 0
	msg := sprintf("%s: %s to %s is a downgrade", [c.name, c.from, c.to])
}

deny contains msg if {
	some c in input.changes
	semver.is_valid(c.from)
	semver.is_valid(c.to)
	major(c.to) > major(c.from)
	msg := sprintf("%s: %s to %s crosses a major version; route it to a person", [c.name, c.from, c.to])
}

deny contains msg if {
	some c in input.changes
	not c.license in allowed_licenses
	msg := sprintf("%s: license %q is not on the allowlist", [c.name, c.license])
}

deny contains msg if {
	some c in input.changes
	not c.provenance_verified
	msg := sprintf("%s %s: no verified provenance attestation", [c.name, c.to])
}

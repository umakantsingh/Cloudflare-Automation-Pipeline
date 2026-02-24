package tests

// ─────────────────────────────────────────────────────────────────────────────
// Terratest: DNS Integration Tests
// Domain: umakant.us
//
// Run: cd tests && go test -v -timeout 10m
// Requires: Go 1.21+, Terratest module
// ─────────────────────────────────────────────────────────────────────────────

import (
	"fmt"
	"net"
	"testing"

	"github.com/stretchr/testify/assert"
)

func TestRootDomainResolves(t *testing.T) {
	t.Parallel()
	domain := "umakant.us"

	ips, err := net.LookupHost(domain)
	assert.NoError(t, err, "DNS lookup should not error")
	assert.NotEmpty(t, ips, "Root domain should resolve to at least one IP")

	fmt.Printf("✅ %s resolves to: %v\n", domain, ips)
}

func TestWWWSubdomainResolves(t *testing.T) {
	t.Parallel()
	domain := "www.umakant.us"

	cname, err := net.LookupCNAME(domain)
	if err != nil {
		// Might resolve directly to A record
		ips, err := net.LookupHost(domain)
		assert.NoError(t, err, "WWW should resolve")
		assert.NotEmpty(t, ips)
	} else {
		assert.NotEmpty(t, cname, "WWW should have CNAME")
		fmt.Printf("✅ %s CNAME → %s\n", domain, cname)
	}
}

func TestMXRecordsExist(t *testing.T) {
	t.Parallel()
	domain := "umakant.us"

	mxRecords, err := net.LookupMX(domain)
	assert.NoError(t, err, "MX lookup should not error")
	assert.NotEmpty(t, mxRecords, "Domain should have MX records")

	for _, mx := range mxRecords {
		fmt.Printf("✅ MX: %s (priority: %d)\n", mx.Host, mx.Pref)
	}
}

func TestTXTRecordsExist(t *testing.T) {
	t.Parallel()
	domain := "umakant.us"

	txtRecords, err := net.LookupTXT(domain)
	assert.NoError(t, err, "TXT lookup should not error")

	hasSPF := false
	for _, txt := range txtRecords {
		if len(txt) > 5 && txt[:5] == "v=spf" {
			hasSPF = true
			fmt.Printf("✅ SPF record found: %s\n", txt)
		}
	}
	assert.True(t, hasSPF, "Domain should have SPF record")
}

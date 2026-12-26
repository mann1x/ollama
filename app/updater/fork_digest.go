//go:build windows || darwin

package updater

import (
	"bufio"
	"context"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"os"
	"path"
	"strings"
	"sync"
	"time"
)

// The fork's installer is not Authenticode-signed: there is no certificate for
// it. Upstream's gate -- a valid signature, checked by WinVerifyTrust -- would
// discard every one of them after downloading it. The gate here is the sha256
// the release itself publishes in sha256sum.txt, read from THE SAME release as
// the installer, so one release cannot vouch for another's bytes.
//
// It is checked twice, in two processes. At download, against the digest the
// check just read; the verified digest is then written beside the staged
// installer as "<bundle>.sha256". At upgrade -- the next app start, a new
// process that remembers nothing -- the bundle is hashed again against that
// file. A bundle with no such file came from somewhere else (an update service
// answering upstream's protocol) and keeps upstream's signature requirement.

const forkChecksumAsset = "sha256sum.txt"

// The sidecar holding the verified digest of a staged installer.
func digestSidecar(bundle string) string { return bundle + ".sha256" }

// The digest the last check read for the asset the next download fetches.
// Set and read by the background checker; the lock is for an immediate check
// racing a download in flight.
var expected struct {
	sync.Mutex
	name, digest string
}

func setExpectedDigest(name, digest string) {
	expected.Lock()
	expected.name, expected.digest = name, digest
	expected.Unlock()
}

// The sha256 a release published for one of its assets.
func fetchForkDigest(ctx context.Context, rel *forkRelease, assetName string) (string, error) {
	url := ""
	for _, a := range rel.Assets {
		if a.Name == forkChecksumAsset {
			url = a.URL
		}
	}
	if url == "" {
		return "", fmt.Errorf("release %s publishes no %s", rel.TagName, forkChecksumAsset)
	}
	req, err := http.NewRequestWithContext(ctx, http.MethodGet, url, nil)
	if err != nil {
		return "", err
	}
	req.Header.Set("Accept", "application/octet-stream")
	client := &http.Client{Timeout: 30 * time.Second}
	resp, err := client.Do(req)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()
	if resp.StatusCode != http.StatusOK {
		return "", fmt.Errorf("%s returned %d", forkChecksumAsset, resp.StatusCode)
	}
	return parseChecksums(io.LimitReader(resp.Body, 1<<20), assetName)
}

// One name's digest in `sha256sum` output ("<hex>  name" or "<hex> *name").
func parseChecksums(r io.Reader, want string) (string, error) {
	scanner := bufio.NewScanner(r)
	for scanner.Scan() {
		fields := strings.Fields(scanner.Text())
		if len(fields) != 2 {
			continue
		}
		digest, name := fields[0], path.Base(strings.TrimPrefix(fields[1], "*"))
		if name != want {
			continue
		}
		if len(digest) != sha256.Size*2 {
			return "", fmt.Errorf("checksum for %s is not a sha256", want)
		}
		if _, err := hex.DecodeString(digest); err != nil {
			return "", fmt.Errorf("checksum for %s is not hex: %w", want, err)
		}
		return strings.ToLower(digest), nil
	}
	if err := scanner.Err(); err != nil {
		return "", err
	}
	return "", fmt.Errorf("no checksum for %s", want)
}

func fileSHA256(name string) (string, error) {
	f, err := os.Open(name)
	if err != nil {
		return "", err
	}
	defer f.Close()
	h := sha256.New()
	if _, err := io.Copy(h, f); err != nil {
		return "", err
	}
	return hex.EncodeToString(h.Sum(nil)), nil
}

// The download-time gate. With no digest on file (an update service's
// answer) there is nothing to check here, and the platform's own
// VerifyDownload decides. With one, the bytes must match it, and the match is
// recorded for the upgrade-time check.
func verifyStagedDigest(staged string) error {
	expected.Lock()
	name, want := expected.name, expected.digest
	expected.Unlock()
	if want == "" {
		return nil
	}
	got, err := fileSHA256(staged)
	if err != nil {
		return err
	}
	if got != want {
		return fmt.Errorf("checksum mismatch for %s: got %s, release published %s", name, got, want)
	}
	if err := os.WriteFile(digestSidecar(staged), []byte(want+"\n"), 0o644); err != nil {
		return fmt.Errorf("record the verified checksum: %w", err)
	}
	slog.Info("update checksum verified", "asset", name, "sha256", want)
	return nil
}

var errNoPublishedDigest = errors.New("no published checksum recorded for this bundle")

// The upgrade-time gate: the staged bundle still hashes to the digest it was
// verified against at download. errNoPublishedDigest when there is no record,
// which the caller answers with upstream's signature requirement.
func stagedDigestMatches(bundle string) error {
	raw, err := os.ReadFile(digestSidecar(bundle))
	if errors.Is(err, os.ErrNotExist) {
		return errNoPublishedDigest
	}
	if err != nil {
		return err
	}
	want := strings.TrimSpace(string(raw))
	got, err := fileSHA256(bundle)
	if err != nil {
		return err
	}
	if got != want {
		return fmt.Errorf("staged %s changed since it was verified: %s, recorded %s", path.Base(bundle), got, want)
	}
	return nil
}

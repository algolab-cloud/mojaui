package moja

import (
	"bytes"
	"errors"
	"io"
	"mime/multipart"
	"net/http"
	"net/http/httptest"
	"net/url"
	"os"
	"strconv"
	"strings"
	"testing"
)

func chooseFiles(t *testing.T, u *Upload, files string) {
	t.Helper()
	body := url.Values{"_uploads": {`{"` + u.ID + `":[` + files + `]}`}}.Encode()
	r := httptest.NewRequest("POST", "/", strings.NewReader(body))
	r.Header.Set("Content-Type", "application/x-www-form-urlencoded")
	if err := Receive(r, u); err != nil {
		t.Fatal(err)
	}
}

func sendPiece(t *testing.T, u *Upload, ref string, at int, piece string) error {
	t.Helper()
	var body bytes.Buffer
	w := multipart.NewWriter(&body)
	w.WriteField("_upload", u.ID)
	w.WriteField("_entry", ref)
	w.WriteField("_at", strconv.Itoa(at))
	part, _ := w.CreateFormFile("_piece", "blob")
	part.Write([]byte(piece))
	w.Close()
	r := httptest.NewRequest("POST", "/", &body)
	r.Header.Set("Content-Type", w.FormDataContentType())
	return Receive(r, u)
}

func TestUpload(t *testing.T) {
	u := NewUpload(UploadOptions{Name: "docs", MaxEntries: 2, MaxFileSize: 10, ChunkSize: 4, Accept: []string{".PDF", "image/*"}})
	defer u.Close()
	chooseFiles(t, u, `{"ref":"1","name":"a.pdf","size":6,"type":""},{"ref":"2","name":"b.exe","size":1},
		{"ref":"3","name":"c","type":"image/png","size":11}`)
	for i, want := range []error{nil, ErrNotAccepted, ErrTooLarge} {
		if got := u.Entries[i].Err; !errors.Is(got, want) {
			t.Errorf("file %d: %v, not %v", i+1, got, want)
		}
	}
	if u.Err() != ErrTooManyFiles {
		t.Errorf("three of two: %v", u.Err())
	}
	u.Cancel("2")
	u.Cancel("3")
	if u.Err() != nil || len(u.Entries) != 1 {
		t.Errorf("after two were taken away: %v, %d", u.Err(), len(u.Entries))
	}

	entry := u.Entries[0]
	if err := sendPiece(t, u, "1", 0, "abcd"); err != nil || entry.Progress() != 66 || entry.Done {
		t.Errorf("first piece: %v, %d%%, %v", err, entry.Progress(), entry.Err)
	}
	if _, err := entry.Open(); err == nil {
		t.Error("half a file can be read")
	}
	if err := sendPiece(t, u, "1", 4, "ef"); err != nil || !entry.Done || len(u.Files()) != 1 {
		t.Fatalf("last piece: %v, %v", err, entry.Err)
	}
	file, err := entry.Open()
	if err != nil {
		t.Fatal(err)
	}
	content, _ := io.ReadAll(file)
	file.Close()
	if string(content) != "abcdef" {
		t.Errorf("arrived as %q", content)
	}
	path := file.Name()
	u.Close()
	if _, err := os.Stat(path); !errors.Is(err, os.ErrNotExist) || len(u.Entries) != 0 {
		t.Errorf("the temporary file is still there: %v", err)
	}
}

// What only a page that is not ours sends.
func TestUploadRefuses(t *testing.T) {
	one := `{"ref":"1","name":"a","size":5}`
	for name, send := range map[string]func(u *Upload) error{
		"more than it said": func(u *Upload) error { return sendPiece(t, u, "1", 0, "abcdef") },
		"out of order":      func(u *Upload) error { return sendPiece(t, u, "1", 3, "ab") },
		"a large piece":     func(u *Upload) error { return sendPiece(t, u, "1", 0, strings.Repeat("a", 9)) },
	} {
		u := NewUpload(UploadOptions{Name: "docs", ChunkSize: 8})
		chooseFiles(t, u, one)
		if err := send(u); err != nil || u.Entries[0].Err == nil || u.Entries[0].file != nil {
			t.Errorf("%s: taken (%v, %v)", name, err, u.Entries[0].Err)
		}
	}
	u := NewUpload(UploadOptions{Name: "docs", ChunkSize: 8})
	chooseFiles(t, u, one)
	r := httptest.NewRequest("POST", "/", http.NoBody)
	r.Header.Set("Content-Type", "multipart/form-data; boundary=x")
	r.ContentLength = 1 << 30
	if err := Receive(r, u); err == nil {
		t.Error("a request of 1 GB was read")
	}
	chooseFiles(t, u, `{"ref":"2","name":"b","size":5}`)
	if len(u.Entries) != 1 || u.Entries[0].Ref != "2" {
		t.Error("the one file did not give way to the next")
	}
	if err := sendPiece(t, u, "1", 0, "abcde"); err != nil || u.Entries[0].Received != 0 {
		t.Errorf("a piece of a cancelled file: %v", err)
	}
}

package moja

import (
	"cmp"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"slices"
	"strconv"
	"strings"
)

// What can be wrong with a file, or with the files together.
var (
	ErrTooLarge     = errors.New("too large")
	ErrNotAccepted  = errors.New("not accepted")
	ErrTooManyFiles = errors.New("too many files")
	// ErrUploadFailed is a file that did not arrive whole. It can be tried again.
	ErrUploadFailed = errors.New("the upload failed")
)

// UploadOptions: the zero value takes one file of any kind, of at most 8 MB,
// when the form is submitted.
type UploadOptions struct {
	// Name is the name of the file field.
	Name string
	// ID is the id of the field on the page, "upload-" and the name by default.
	ID string
	// Accept are endings and kinds: ".png", "image/png", "image/*". None is all.
	// What the browser says of a file is not proof: look at the content before
	// you rely on it.
	Accept      []string
	MaxEntries  int
	MaxFileSize int64
	// Auto sends a file as soon as it is chosen.
	Auto bool
	// ChunkSize is how much goes with one request, 256 KB by default. The
	// progress moves once for each.
	ChunkSize int64
	// Address is where the pieces are sent, "upload" by default: the page's own
	// address with the last part replaced. Its answer draws the form again.
	Address string
	// Validate refuses a file by its name, size or type.
	Validate func(*UploadEntry) error
	// Write takes the pieces, in order. By default they go to a temporary file.
	Write func(entry *UploadEntry, piece []byte) error
}

// Upload is a file field with what was chosen and what has arrived. It lives on
// the server, with the person's session, for as long as the form is open, and
// one request at a time may use it.
//
//	receipts := moja.NewUpload(moja.UploadOptions{Name: "receipts", Accept: []string{".pdf"}})
//
// Every handler of the form (its change, its submit, and Address) begins with
// Receive, and answers with the form drawn again by hx-swap="patch":
//
//	if err := moja.Receive(r, receipts); err != nil { ... }
//
// On submit, Files has what has arrived. Close removes what was not kept.
type Upload struct {
	UploadOptions
	Entries []*UploadEntry
	tooMany bool
}

// UploadEntry is one file. Name, Size, Type and Path are what the browser says.
type UploadEntry struct {
	Ref          string
	Name         string
	RelativePath string
	Size         int64
	Type         string
	LastModified int64
	// Received is how much has arrived.
	Received int64
	// Done says that all of it has.
	Done bool
	// Err is why it was refused, or why it stopped.
	Err error
	// Upload is the field that it belongs to.
	Upload *Upload
	// Data is for Write.
	Data any

	file    *os.File
	started bool
}

// NewUpload is a field with nothing in it.
func NewUpload(o UploadOptions) *Upload {
	o.ID = cmp.Or(o.ID, "upload-"+o.Name)
	o.MaxEntries = cmp.Or(o.MaxEntries, 1)
	o.MaxFileSize = cmp.Or(o.MaxFileSize, 8_000_000)
	o.ChunkSize = cmp.Or(o.ChunkSize, 256<<10)
	o.Address = cmp.Or(o.Address, "upload")
	return &Upload{UploadOptions: o}
}

// Receive takes what a request holds for these fields of a form: the files that
// were chosen, or a piece of one. Give it all the fields of the form at once. An
// error is a request that no page of ours sends.
func Receive(r *http.Request, uploads ...*Upload) error {
	if strings.HasPrefix(r.Header.Get("Content-Type"), "multipart/form-data") && r.MultipartForm == nil {
		var limit int64
		for _, u := range uploads {
			limit = max(limit, u.ChunkSize+64<<10)
		}
		if r.ContentLength < 0 || r.ContentLength > limit {
			return fmt.Errorf("upload: a request of %d bytes", r.ContentLength)
		}
		if err := r.ParseMultipartForm(limit); err != nil {
			return fmt.Errorf("upload: %w", err)
		}
	} else if err := r.ParseForm(); err != nil {
		return fmt.Errorf("upload: %w", err)
	}
	var fields map[string][]chosenFile
	if chosen := r.Form.Get("_uploads"); chosen != "" {
		if err := json.Unmarshal([]byte(chosen), &fields); err != nil {
			return fmt.Errorf("upload: %w", err)
		}
	}
	for _, u := range uploads {
		u.choose(fields[u.ID])
		if r.Form.Get("_upload") == u.ID {
			if err := u.piece(r); err != nil {
				return err
			}
		}
	}
	return nil
}

type chosenFile struct {
	Ref          string `json:"ref"`
	Name         string `json:"name"`
	RelativePath string `json:"relative_path"`
	Size         int64  `json:"size"`
	Type         string `json:"type"`
	LastModified int64  `json:"last_modified"`
}

func (u *Upload) choose(files []chosenFile) {
	files = slices.DeleteFunc(files, func(f chosenFile) bool { return f.Ref == "" || u.entry(f.Ref) != nil })
	// The one file of a field gives way to another.
	if u.MaxEntries == 1 && len(files) == 1 {
		u.Close()
	}
	// More than the limit are kept, to say so of them, but not without end.
	room := max(u.MaxEntries*2, 100) - len(u.Entries)
	for _, f := range files[:min(len(files), max(room, 0))] {
		entry := &UploadEntry{
			Ref: f.Ref, Name: f.Name, RelativePath: f.RelativePath, Size: f.Size, Type: f.Type,
			LastModified: f.LastModified, Upload: u,
		}
		switch {
		case f.Size > u.MaxFileSize || f.Size < 0:
			entry.Err = ErrTooLarge
		case !u.accepts(entry):
			entry.Err = ErrNotAccepted
		case u.Validate != nil:
			entry.Err = u.Validate(entry)
		}
		u.Entries = append(u.Entries, entry)
	}
	u.count()
}

func (u *Upload) count() { u.tooMany = len(u.Entries) > u.MaxEntries }

func (u *Upload) accepts(entry *UploadEntry) bool {
	if len(u.Accept) == 0 {
		return true
	}
	ending := strings.ToLower(filepath.Ext(entry.Name))
	return slices.ContainsFunc(u.Accept, func(kind string) bool {
		if family, ok := strings.CutSuffix(kind, "/*"); ok {
			return strings.HasPrefix(entry.Type, family+"/")
		}
		return strings.ToLower(kind) == ending && ending != "" || kind == entry.Type && kind != ""
	})
}

func (u *Upload) entry(ref string) *UploadEntry {
	for _, entry := range u.Entries {
		if entry.Ref == ref {
			return entry
		}
	}
	return nil
}

// ready says whether the browser may send this file: it is one of the first
// that there is room for.
func (u *Upload) ready(entry *UploadEntry) bool {
	return entry.started || entry.Err == nil && slices.Index(u.Entries, entry) < u.MaxEntries
}

func (u *Upload) piece(r *http.Request) error {
	entry := u.entry(r.Form.Get("_entry"))
	// Cancelled while it was on its way, or failed before.
	if entry == nil || entry.Err != nil || entry.Done || !u.ready(entry) {
		return nil
	}
	if at, err := strconv.ParseInt(r.Form.Get("_at"), 10, 64); err != nil || at != entry.Received {
		entry.fail(ErrUploadFailed)
		return nil
	}
	file, _, err := r.FormFile("_piece")
	if err != nil {
		return fmt.Errorf("upload %s: %w", u.Name, err)
	}
	defer file.Close()
	piece, err := io.ReadAll(io.LimitReader(file, u.ChunkSize+1))
	if err != nil {
		return fmt.Errorf("upload %s: %w", u.Name, err)
	}
	if int64(len(piece)) > u.ChunkSize || entry.Received+int64(len(piece)) > entry.Size || len(piece) == 0 {
		entry.fail(ErrTooLarge)
		return nil
	}
	entry.started = true
	write := u.Write
	if write == nil {
		write = toFile
	}
	if err := write(entry, piece); err != nil {
		entry.fail(fmt.Errorf("%w: %w", ErrUploadFailed, err))
		return nil
	}
	entry.Received += int64(len(piece))
	entry.Done = entry.Received == entry.Size
	return nil
}

func toFile(entry *UploadEntry, piece []byte) error {
	if entry.file == nil {
		file, err := os.CreateTemp("", "upload-")
		if err != nil {
			return err
		}
		entry.file = file
	}
	_, err := entry.file.Write(piece)
	return err
}

func (e *UploadEntry) fail(err error) {
	e.Err = err
	e.drop()
}

// drop removes the temporary file.
func (e *UploadEntry) drop() {
	if e.file != nil {
		e.file.Close()
		os.Remove(e.file.Name())
		e.file = nil
	}
}

// Progress is how much has arrived, of 100.
func (e *UploadEntry) Progress() int {
	if e.Done {
		return 100
	}
	if e.Size <= 0 {
		return 0
	}
	return int(e.Received * 100 / e.Size)
}

// Open reads a file that has arrived. Close it when you are done. With a Write of
// your own there is nothing to open.
func (e *UploadEntry) Open() (*os.File, error) {
	if !e.Done || e.file == nil {
		return nil, fmt.Errorf("upload %s: %w", e.Name, os.ErrNotExist)
	}
	return os.Open(e.file.Name())
}

// Err is what is wrong with the files together: ErrTooManyFiles, or nil.
func (u *Upload) Err() error {
	if u.tooMany {
		return ErrTooManyFiles
	}
	return nil
}

// Files are those that have arrived.
func (u *Upload) Files() []*UploadEntry {
	return slices.DeleteFunc(slices.Clone(u.Entries), func(e *UploadEntry) bool { return !e.Done || e.Err != nil })
}

// Cancel takes the file with this ref away, as the person asked.
func (u *Upload) Cancel(ref string) {
	u.Entries = slices.DeleteFunc(u.Entries, func(e *UploadEntry) bool {
		if e.Ref == ref {
			e.drop()
		}
		return e.Ref == ref
	})
	u.count()
}

// Close empties the field and removes the temporary files. Call it once you have
// kept what you want, and when the session ends.
func (u *Upload) Close() {
	for _, entry := range u.Entries {
		entry.drop()
	}
	u.Entries = nil
	u.count()
}

// refs are those of the files for which this holds, as the script reads them.
func (u *Upload) refs(holds func(*UploadEntry) bool) string {
	var refs []string
	for _, entry := range u.Entries {
		if holds(entry) {
			refs = append(refs, entry.Ref)
		}
	}
	return strings.Join(refs, ",")
}

func (u *Upload) errorRefs() string {
	refs := u.refs(func(e *UploadEntry) bool { return e.Err != nil })
	if u.tooMany {
		refs = strings.Trim(refs+","+u.ID, ",")
	}
	return refs
}

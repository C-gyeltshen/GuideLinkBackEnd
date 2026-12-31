package agency

import (
	"context"
	"errors"
	"sync"
)

var (
	ErrAgencyNotFound = errors.New("agency not found")
	ErrAgencyExists   = errors.New("agency already exists")
)

// AgencyRepository defines the persistence contract for Agency records.
type AgencyRepository interface {
	Get(ctx context.Context, id string) (*Agency, error)
	GetByCID(ctx context.Context, cid string) (*Agency, error)
	List(ctx context.Context) ([]*Agency, error)
	Create(ctx context.Context, a *Agency) error
	Update(ctx context.Context, a *Agency) error
	Delete(ctx context.Context, id string) error
}

// Compile-time check that MemoryAgencyRepository satisfies AgencyRepository.
var _ AgencyRepository = (*MemoryAgencyRepository)(nil)

// MemoryAgencyRepository is a thread-safe in-memory implementation for tests or local prototyping.
type MemoryAgencyRepository struct {
	mu    sync.RWMutex
	items map[string]*Agency
}

func NewMemoryAgencyRepository() *MemoryAgencyRepository {
	return &MemoryAgencyRepository{
		items: make(map[string]*Agency),
	}
}

func (r *MemoryAgencyRepository) Get(ctx context.Context, id string) (*Agency, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	a, ok := r.items[id]
	if !ok {
		return nil, ErrAgencyNotFound
	}
	copyAgency := *a
	return &copyAgency, nil
}

func (r *MemoryAgencyRepository) GetByCID(ctx context.Context, cid string) (*Agency, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	for _, a := range r.items {
		if a.CID == cid {
			copyAgency := *a
			return &copyAgency, nil
		}
	}
	return nil, ErrAgencyNotFound
}

func (r *MemoryAgencyRepository) List(ctx context.Context) ([]*Agency, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	out := make([]*Agency, 0, len(r.items))
	for _, a := range r.items {
		copyAgency := *a
		out = append(out, &copyAgency)
	}
	return out, nil
}

func (r *MemoryAgencyRepository) Create(ctx context.Context, a *Agency) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	if a == nil {
		return errors.New("agency cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.items[a.ID]; exists {
		return ErrAgencyExists
	}
	copyAgency := *a
	r.items[a.ID] = &copyAgency
	return nil
}

func (r *MemoryAgencyRepository) Update(ctx context.Context, a *Agency) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	if a == nil {
		return errors.New("agency cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.items[a.ID]; !exists {
		return ErrAgencyNotFound
	}
	copyAgency := *a
	r.items[a.ID] = &copyAgency
	return nil
}

func (r *MemoryAgencyRepository) Delete(ctx context.Context, id string) error {
	if err := ctx.Err(); err != nil {
		return err
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.items[id]; !exists {
		return ErrAgencyNotFound
	}
	delete(r.items, id)
	return nil
}

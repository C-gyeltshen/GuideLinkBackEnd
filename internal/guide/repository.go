package guide

import (
	"context"
	"errors"
	"sync"
)

var (
	ErrGuideNotFound = errors.New("guide not found")
	ErrGuideExists   = errors.New("guide already exists")
)

// GuideRepository defines the persistence contract for Guide records.
type GuideRepository interface {
	Get(ctx context.Context, id string) (*Guide, error)
	List(ctx context.Context) ([]*Guide, error)
	Create(ctx context.Context, g *Guide) error
	Update(ctx context.Context, g *Guide) error
	Delete(ctx context.Context, id string) error
}

// MemoryGuideRepository is a thread-safe in-memory implementation useful for tests or prototyping.
type MemoryGuideRepository struct {
	mu    sync.RWMutex
	items map[string]*Guide
}

func NewMemoryGuideRepository() *MemoryGuideRepository {
	return &MemoryGuideRepository{
		items: make(map[string]*Guide),
	}
}

func (r *MemoryGuideRepository) Get(ctx context.Context, id string) (*Guide, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	g, ok := r.items[id]
	if !ok {
		return nil, ErrGuideNotFound
	}
	copyGuide := *g
	return &copyGuide, nil
}

func (r *MemoryGuideRepository) List(ctx context.Context) ([]*Guide, error) {
	if err := ctx.Err(); err != nil {
		return nil, err
	}

	r.mu.RLock()
	defer r.mu.RUnlock()

	out := make([]*Guide, 0, len(r.items))
	for _, g := range r.items {
		copyGuide := *g
		out = append(out, &copyGuide)
	}
	return out, nil
}

func (r *MemoryGuideRepository) Create(ctx context.Context, g *Guide) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	if g == nil {
		return errors.New("guide cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.items[g.ID]; exists {
		return ErrGuideExists
	}
	copyGuide := *g
	r.items[g.ID] = &copyGuide
	return nil
}

func (r *MemoryGuideRepository) Update(ctx context.Context, g *Guide) error {
	if err := ctx.Err(); err != nil {
		return err
	}
	if g == nil {
		return errors.New("guide cannot be nil")
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.items[g.ID]; !exists {
		return ErrGuideNotFound
	}
	copyGuide := *g
	r.items[g.ID] = &copyGuide
	return nil
}

func (r *MemoryGuideRepository) Delete(ctx context.Context, id string) error {
	if err := ctx.Err(); err != nil {
		return err
	}

	r.mu.Lock()
	defer r.mu.Unlock()

	if _, exists := r.items[id]; !exists {
		return ErrGuideNotFound
	}
	delete(r.items, id)
	return nil
}

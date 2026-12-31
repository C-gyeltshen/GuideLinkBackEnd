package guide

import (
	"context"
	"errors"
	"fmt"
	"strings"

	"github.com/google/uuid"
)

var (
	ErrInvalidGuideID   = errors.New("guide id is required")
	ErrInvalidGuideName = errors.New("guide name is required")
	ErrInvalidGuideCID  = errors.New("guide cid is required")
)

type Service struct {
	repo GuideRepository
}

func NewService(repo GuideRepository) *Service {
	return &Service{repo: repo}
}

func (s *Service) GetByID(ctx context.Context, id string) (*Guide, error) {
	id = strings.TrimSpace(id)
	if id == "" {
		return nil, ErrInvalidGuideID
	}
	return s.repo.Get(ctx, id)
}

func (s *Service) List(ctx context.Context) ([]*Guide, error) {
	return s.repo.List(ctx)
}

func (s *Service) Create(ctx context.Context, g *Guide) (*Guide, error) {
	if g == nil {
		return nil, errors.New("guide cannot be nil")
	}

	normalized := &Guide{
		ID:   strings.TrimSpace(g.ID),
		Name: strings.TrimSpace(g.Name),
		CID:  strings.TrimSpace(g.CID),
	}
	if err := validateGuide(normalized, false); err != nil {
		return nil, err
	}
	if normalized.ID == "" {
		normalized.ID = uuid.NewString()
	}

	if err := s.repo.Create(ctx, normalized); err != nil {
		return nil, fmt.Errorf("create guide: %w", err)
	}
	return normalized, nil
}

func (s *Service) Update(ctx context.Context, g *Guide) (*Guide, error) {
	if g == nil {
		return nil, errors.New("guide cannot be nil")
	}

	normalized := &Guide{
		ID:   strings.TrimSpace(g.ID),
		Name: strings.TrimSpace(g.Name),
		CID:  strings.TrimSpace(g.CID),
	}
	if err := validateGuide(normalized, true); err != nil {
		return nil, err
	}

	if err := s.repo.Update(ctx, normalized); err != nil {
		return nil, fmt.Errorf("update guide: %w", err)
	}
	return normalized, nil
}

func (s *Service) Delete(ctx context.Context, id string) error {
	id = strings.TrimSpace(id)
	if id == "" {
		return ErrInvalidGuideID
	}
	if err := s.repo.Delete(ctx, id); err != nil {
		return fmt.Errorf("delete guide: %w", err)
	}
	return nil
}

func validateGuide(g *Guide, requireID bool) error {
	if requireID && g.ID == "" {
		return ErrInvalidGuideID
	}
	if g.Name == "" {
		return ErrInvalidGuideName
	}
	if g.CID == "" {
		return ErrInvalidGuideCID
	}
	return nil
}

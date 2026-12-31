package agency

import (
	"context"
	"errors"
	"fmt"
	"strings"

	"github.com/google/uuid"
)

var (
	ErrInvalidAgencyID   = errors.New("agency id is required")
	ErrInvalidAgencyName = errors.New("agency name is required")
	ErrInvalidAgencyCID  = errors.New("agency cid is required")
)

type Service struct {
	repo AgencyRepository
}

func NewService(repo AgencyRepository) *Service {
	return &Service{repo: repo}
}

func (s *Service) GetByID(ctx context.Context, id string) (*Agency, error) {
	id = strings.TrimSpace(id)
	if id == "" {
		return nil, ErrInvalidAgencyID
	}
	return s.repo.Get(ctx, id)
}

func (s *Service) GetByCID(ctx context.Context, cid string) (*Agency, error) {
	cid = strings.TrimSpace(cid)
	if cid == "" {
		return nil, ErrInvalidAgencyCID
	}
	return s.repo.GetByCID(ctx, cid)
}

func (s *Service) List(ctx context.Context) ([]*Agency, error) {
	return s.repo.List(ctx)
}

func (s *Service) Create(ctx context.Context, a *Agency) (*Agency, error) {
	if a == nil {
		return nil, errors.New("agency cannot be nil")
	}

	normalized := &Agency{
		ID:   strings.TrimSpace(a.ID),
		Name: strings.TrimSpace(a.Name),
		CID:  strings.TrimSpace(a.CID),
	}
	if err := validateAgency(normalized, false); err != nil {
		return nil, err
	}
	if normalized.ID == "" {
		normalized.ID = uuid.NewString()
	}

	// Guard against duplicate CIDs when using non-unique or in-memory stores.
	if existing, err := s.repo.GetByCID(ctx, normalized.CID); err == nil && existing != nil {
		return nil, ErrAgencyExists
	} else if err != nil && !errors.Is(err, ErrAgencyNotFound) {
		return nil, fmt.Errorf("check agency cid: %w", err)
	}

	if err := s.repo.Create(ctx, normalized); err != nil {
		return nil, fmt.Errorf("create agency: %w", err)
	}
	return normalized, nil
}

func (s *Service) Update(ctx context.Context, a *Agency) (*Agency, error) {
	if a == nil {
		return nil, errors.New("agency cannot be nil")
	}

	normalized := &Agency{
		ID:   strings.TrimSpace(a.ID),
		Name: strings.TrimSpace(a.Name),
		CID:  strings.TrimSpace(a.CID),
	}
	if err := validateAgency(normalized, true); err != nil {
		return nil, err
	}

	if err := s.repo.Update(ctx, normalized); err != nil {
		return nil, fmt.Errorf("update agency: %w", err)
	}
	return normalized, nil
}

func (s *Service) Delete(ctx context.Context, id string) error {
	id = strings.TrimSpace(id)
	if id == "" {
		return ErrInvalidAgencyID
	}
	if err := s.repo.Delete(ctx, id); err != nil {
		return fmt.Errorf("delete agency: %w", err)
	}
	return nil
}

func validateAgency(a *Agency, requireID bool) error {
	if requireID && a.ID == "" {
		return ErrInvalidAgencyID
	}
	if a.Name == "" {
		return ErrInvalidAgencyName
	}
	if a.CID == "" {
		return ErrInvalidAgencyCID
	}
	return nil
}

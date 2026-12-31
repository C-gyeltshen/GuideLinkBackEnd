package main

import (
	"context"
	"database/sql"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	_ "github.com/jackc/pgx/v5/stdlib"

	"guide-link-be/internal/agency"
	"guide-link-be/internal/guide"
)

func main() {
	addr := envOrDefault("ADDR", ":8080")
	dbURL := os.Getenv("DATABASE_URL")

	var (
		guideRepo  guide.GuideRepository
		agencyRepo agency.AgencyRepository
		db         *sql.DB
	)

	if dbURL != "" {
		var err error
		db, err = sql.Open("pgx", dbURL)
		if err != nil {
			log.Fatalf("open db: %v", err)
		}
		defer db.Close()

		pingCtx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
		defer cancel()
		if err := db.PingContext(pingCtx); err != nil {
			log.Fatalf("ping db: %v", err)
		}

		// Swap in your SQLGuideRepository once you add its full CRUD methods.
		guideRepo = guide.NewMemoryGuideRepository()
		agencyRepo = agency.NewMemoryAgencyRepository()	
		log.Println("using PostgreSQL for agency repository (memory for guide)")
	} else {
		guideRepo = guide.NewMemoryGuideRepository()
		agencyRepo = agency.NewMemoryAgencyRepository()
		log.Println("using in-memory repositories (set DATABASE_URL for PostgreSQL)")
	}

	guideSvc := guide.NewService(guideRepo)
	agencySvc := agency.NewService(agencyRepo)

	mux := http.NewServeMux()
	mux.HandleFunc("GET /healthz", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, http.StatusOK, map[string]string{"status": "ok"})
	})

	registerGuideRoutes(mux, guideSvc)
	registerAgencyRoutes(mux, agencySvc)

	srv := &http.Server{
		Addr:              addr,
		Handler:           withTimeout(mux, 15*time.Second),
		ReadHeaderTimeout: 5 * time.Second,
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt, syscall.SIGTERM)
	defer stop()

	go func() {
		log.Printf("server listening on %s", addr)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			log.Fatalf("listen: %v", err)
		}
	}()

	<-ctx.Done()
	log.Println("shutting down...")

	shutdownCtx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()
	if err := srv.Shutdown(shutdownCtx); err != nil {
		log.Printf("shutdown error: %v", err)
	}
}

func registerGuideRoutes(mux *http.ServeMux, svc *guide.Service) {
	mux.HandleFunc("GET /guides", func(w http.ResponseWriter, r *http.Request) {
		items, err := svc.List(r.Context())
		if err != nil {
			writeServiceError(w, err)
			return
		}
		writeJSON(w, http.StatusOK, items)
	})

	mux.HandleFunc("POST /guides", func(w http.ResponseWriter, r *http.Request) {
		var req guide.Guide
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "invalid json"})
			return
		}
		created, err := svc.Create(r.Context(), &req)
		if err != nil {
			writeServiceError(w, err)
			return
		}
		writeJSON(w, http.StatusCreated, created)
	})

	mux.HandleFunc("GET /guides/{id}", func(w http.ResponseWriter, r *http.Request) {
		item, err := svc.GetByID(r.Context(), r.PathValue("id"))
		if err != nil {
			writeServiceError(w, err)
			return
		}
		writeJSON(w, http.StatusOK, item)
	})

	mux.HandleFunc("PUT /guides/{id}", func(w http.ResponseWriter, r *http.Request) {
		var req guide.Guide
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "invalid json"})
			return
		}
		req.ID = r.PathValue("id")
		updated, err := svc.Update(r.Context(), &req)
		if err != nil {
			writeServiceError(w, err)
			return
		}
		writeJSON(w, http.StatusOK, updated)
	})

	mux.HandleFunc("DELETE /guides/{id}", func(w http.ResponseWriter, r *http.Request) {
		if err := svc.Delete(r.Context(), r.PathValue("id")); err != nil {
			writeServiceError(w, err)
			return
		}
		w.WriteHeader(http.StatusNoContent)
	})
}

func registerAgencyRoutes(mux *http.ServeMux, svc *agency.Service) {
	mux.HandleFunc("GET /agencies", func(w http.ResponseWriter, r *http.Request) {
		if cid := r.URL.Query().Get("cid"); cid != "" {
			item, err := svc.GetByCID(r.Context(), cid)
			if err != nil {
				writeServiceError(w, err)
				return
			}
			writeJSON(w, http.StatusOK, item)
			return
		}
		items, err := svc.List(r.Context())
		if err != nil {
			writeServiceError(w, err)
			return
		}
		writeJSON(w, http.StatusOK, items)
	})

	mux.HandleFunc("POST /agencies", func(w http.ResponseWriter, r *http.Request) {
		var req agency.Agency
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "invalid json"})
			return
		}
		created, err := svc.Create(r.Context(), &req)
		if err != nil {
			writeServiceError(w, err)
			return
		}
		writeJSON(w, http.StatusCreated, created)
	})

	mux.HandleFunc("GET /agencies/{id}", func(w http.ResponseWriter, r *http.Request) {
		item, err := svc.GetByID(r.Context(), r.PathValue("id"))
		if err != nil {
			writeServiceError(w, err)
			return
		}
		writeJSON(w, http.StatusOK, item)
	})

	mux.HandleFunc("PUT /agencies/{id}", func(w http.ResponseWriter, r *http.Request) {
		var req agency.Agency
		if err := json.NewDecoder(r.Body).Decode(&req); err != nil {
			writeJSON(w, http.StatusBadRequest, map[string]string{"error": "invalid json"})
			return
		}
		req.ID = r.PathValue("id")
		updated, err := svc.Update(r.Context(), &req)
		if err != nil {
			writeServiceError(w, err)
			return
		}
		writeJSON(w, http.StatusOK, updated)
	})

	mux.HandleFunc("DELETE /agencies/{id}", func(w http.ResponseWriter, r *http.Request) {
		if err := svc.Delete(r.Context(), r.PathValue("id")); err != nil {
			writeServiceError(w, err)
			return
		}
		w.WriteHeader(http.StatusNoContent)
	})
}

func writeServiceError(w http.ResponseWriter, err error) {
	switch {
	case errors.Is(err, guide.ErrGuideNotFound), errors.Is(err, agency.ErrAgencyNotFound):
		writeJSON(w, http.StatusNotFound, map[string]string{"error": err.Error()})
	case errors.Is(err, agency.ErrAgencyExists), errors.Is(err, guide.ErrGuideExists):
		writeJSON(w, http.StatusConflict, map[string]string{"error": err.Error()})
	case errors.Is(err, guide.ErrInvalidGuideID),
		errors.Is(err, guide.ErrInvalidGuideName),
		errors.Is(err, guide.ErrInvalidGuideCID),
		errors.Is(err, agency.ErrInvalidAgencyID),
		errors.Is(err, agency.ErrInvalidAgencyName),
		errors.Is(err, agency.ErrInvalidAgencyCID):
		writeJSON(w, http.StatusBadRequest, map[string]string{"error": err.Error()})
	default:
		log.Printf("internal error: %v", err)
		writeJSON(w, http.StatusInternalServerError, map[string]string{"error": "internal server error"})
	}
}

func writeJSON(w http.ResponseWriter, status int, payload any) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	_ = json.NewEncoder(w).Encode(payload)
}

func withTimeout(next http.Handler, d time.Duration) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		ctx, cancel := context.WithTimeout(r.Context(), d)
		defer cancel()
		next.ServeHTTP(w, r.WithContext(ctx))
	})
}

func envOrDefault(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

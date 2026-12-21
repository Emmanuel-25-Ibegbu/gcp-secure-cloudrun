resource "google_secret_manager_secret" "psp_secret_key" {
  secret_id = "psp-secret-key"

  replication {
    auto {}
  }

  depends_on = [google_project_service.apis]
}

resource "google_secret_manager_secret_iam_member" "runtime_reads_psp_key" {
  secret_id = google_secret_manager_secret.psp_secret_key.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.api_runtime.email}"
}

output "ip" {
  value = google_compute_address.ip.address
}

output "tunel_ssh" {
  value = "ssh -i ${var.ssh_private_key_path} -N -L 1521:127.0.0.1:1521 ${var.ssh_user}@${google_compute_address.ip.address}"
}

output "arrancar_vm" {
  value = "gcloud compute instances start ${var.name} --zone ${var.zone} --project ${var.project_id}"
}

output "whoami_url" {
  value = "https://whoami.${google_compute_address.ip.address}.sslip.io"
}

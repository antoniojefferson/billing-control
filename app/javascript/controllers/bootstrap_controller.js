import { Controller } from "@hotwired/stimulus"
import * as bootstrap from "bootstrap"

// Connects to data-controller="bootstrap"
export default class extends Controller {
  connect() {
    document.querySelectorAll('[data-bs-toggle="tooltip"]').forEach(
      el => new bootstrap.Tooltip(el)
    )
    document.querySelectorAll('[data-bs-toggle="popover"]').forEach(
      el => new bootstrap.Popover(el)
    )
  }
}

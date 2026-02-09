import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static targets = ['iconText', 'spinner']

  submitStart(event) {
    const button = event.target.querySelector('[type="submit"]');
    if (!button) return;

    button.disabled = true;
    if (this.hasIconTextTarget) this.iconTextTarget.classList.add('d-none');
    if (this.hasSpinnerTarget) this.spinnerTarget.classList.remove('d-none');
  }

  submitEnd(event) {
    const button = event.target.querySelector('[type="submit"]');
    if (!button) return;

    button.disabled = false;
    if (this.hasIconTextTarget) this.iconTextTarget.classList.remove('d-none');
    if (this.hasSpinnerTarget) this.spinnerTarget.classList.add('d-none');
  }
}
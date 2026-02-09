import { Controller } from '@hotwired/stimulus';
import { Modal } from 'bootstrap';

export default class extends Controller {
  static targets = ['form'];
  static values = { locale: String };

  connect() {
    this.modal = new Modal(this.element);
  }

  setRecordId(event) {
    const recordId = event.currentTarget.dataset.id;
    const locale = this.localeValue;
    const formUrl = `/${locale}/clients/${recordId}`;
    
    this.formTarget.action = formUrl;
  }
}
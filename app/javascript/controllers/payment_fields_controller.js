import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ['select', 'container']
  static values = { locale: String };

  connect() {
    const errors = JSON.parse(this.containerTarget.dataset.errors) || []
    this.currentSettings = JSON.parse(this.containerTarget.dataset.initial || '{}')
    this.currentSettingsErrors = errors.length > 0 ? errors[0].split('|') : errors
    this.renderFields(this.currentSettings)
    
    if (this.selectTarget.dataset.current) {
      this.fetchAndRender(this.selectTarget.dataset.current)
    }

    this.selectTarget.addEventListener('change', () => {
      this.currentSettings = {}
      this.fetchAndRender(this.selectTarget.value)
    })
  }

  async fetchAndRender(key) {
    if (!key) { 
      this.containerTarget.innerHTML = ''
      return
    }
    const locale = this.localeValue;
    const res = await fetch(`/${locale}/payment_methods/fields?key=${encodeURIComponent(key)}`)
    const fields = await res.json()
    this.renderFields(fields)
  }

  renderFields(fields) {
    this.containerTarget.innerHTML = ''
    fields.forEach((field, index) => {
      const value = this.currentSettings.length > 0 ? this.currentSettings[index]['value'] : []
      const input = this.buildInput(field, value)
      this.containerTarget.appendChild(input)
    })
  }

  buildInput(field, value) {
    const wrapper = document.createElement('div')
    wrapper.className = `mb-3 ${field.responsive_class ? field.responsive_class : ''}`

    const label = document.createElement('label')
    label.className = 'form-label fw-bold'
    label.textContent = field.label || field.name

    const hasError = this.currentSettingsErrors.some(error => error.includes(field.name));
    const indexError = this.currentSettingsErrors.findIndex(error => error.includes(field.name));
    const invalidFeedback = document.createElement('div')
    invalidFeedback.className = 'invalid-feedback'
    invalidFeedback.textContent = hasError ? this.currentSettingsErrors[indexError].split('=>')[1] : ''

    let input
    switch(field.type) {
      case 'integer': input = document.createElement('input'); input.type = 'number'; break
      case 'boolean': input = document.createElement('input'); input.type = 'checkbox'; input.checked = !!value; break
      case 'text': input = document.createElement('textarea'); break
      case 'select':
        input = document.createElement('select')
        if (input) {
          (field.options || []).forEach(opt => {
            const o = document.createElement('option')
            o.value = opt.value ?? opt
            o.text = opt.label ?? opt
            if (String(o.value) === String(value)) o.selected = true
            input.appendChild(o)
          })
        }
        break
      default: input = document.createElement('input'); input.type = 'text'
    }

    input.className = {
      'boolean': 'form-check-input',
      'select': 'form-select',
    }[field.type] || 'form-control'

    input.name = `client[payment_method_settings][${field.name}]`
    label.htmlFor = `pms_${field.name}`
    input.id = `pms_${field.name}`
    if (field.type !== 'boolean') input.value = value ?? ''
    if (hasError) input.classList.add('is-invalid')

    wrapper.appendChild(label)
    wrapper.appendChild(input)
    wrapper.appendChild(invalidFeedback)
    return wrapper
  }
}
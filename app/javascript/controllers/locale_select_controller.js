import { Controller } from '@hotwired/stimulus'

export default class extends Controller {
  static values = {
    supported: Array,
    fallback: String,
    labels: Object
  }

  connect() {
    this.ensureElementIsSelect()
    this.populateOptions()
    this.syncSelectedWithCurrentLocale()
  }

  change(event) {
    const target = event?.target || this.element
    const next = target.value
    this.redirectToLocale(next)
  }

  ensureElementIsSelect() {
    if (this.element.tagName !== 'SELECT') {
      const select = document.createElement('select')
      select.className = this.element.className || 'form-select form-select-sm'
      select.dataset.action = 'change->locale-select#change'
      this.element.replaceWith(select)
      this.element = select
    }
  }

  populateOptions() {
    const supported = this.supportedValue?.length ? this.supportedValue : ['pt-BR', 'en-US']
    const labels = this.labelsValue || {}
    this.element.innerHTML = ''

    supported.forEach(code => {
      const opt = document.createElement('option')
      opt.value = code
      opt.textContent = labels[code] || code
      this.element.appendChild(opt)
    })
  }

  currentLocale() {
    const supported = this.supportedValue?.length ? this.supportedValue : ['pt-BR', 'en-US']
    const url = new URL(window.location.href)
    const segments = url.pathname.split('/').filter(Boolean)
    const fromPath = segments[0] && supported.includes(segments[0]) ? segments[0] : null
    const fromStorage = (() => { try { return localStorage.getItem('preferredLocale') } catch(e) { return null } })()
    return fromPath || fromStorage || this.fallbackValue || supported[0]
  }

  syncSelectedWithCurrentLocale() {
    const current = this.currentLocale()
    const option = Array.from(this.element.options).find(o => o.value === current)
    if (option) this.element.value = current
  }

  redirectToLocale(target) {
    const supported = this.supportedValue?.length ? this.supportedValue : ['pt-BR', 'en-US']
    const url = new URL(window.location.href)
    const segments = url.pathname.split('/').filter(Boolean)

    if (segments.length && supported.includes(segments[0])) {
      segments[0] = target
    } else {
      segments.unshift(target)
    }

    url.pathname = '/' + segments.join('/')
    try { localStorage.setItem('preferredLocale', target) } catch(e) {}
    window.location.assign(url.toString())
  }
}
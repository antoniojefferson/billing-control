module ApplicationHelper
  def form_field(form, attribute, label_text, type = :text_field, html_options = {}, help_message: nil)
    field_classes = 'form-control'
    field_classes += ' is-invalid' if form.object.errors[attribute].any?

    html_options[:class] = "#{field_classes} #{html_options[:class]}"

    content_tag(:div, class: 'form-group mb-3') do
      label_with_help = form.label(attribute, class: 'form-label fw-bold') do
        concat label_text
        if help_message.present?
          concat(
            content_tag(:span, class: 'ms-2 text-muted',
                        data: { bs_toggle: 'tooltip', bs_placement: 'top' },
                        title: help_message) do
              content_tag(:i, '', class: 'bi bi-question-circle')
            end
          )
        end
      end

      concat label_with_help
      concat form.send(type, attribute, html_options)

      if form.object.errors[attribute].any?
        concat content_tag(:div, class: 'invalid-feedback') {
          form.object.errors.full_messages_for(attribute).to_sentence
        }
      end
    end
  end

  def form_select_field(form, attribute, label_text, collection = [], text_blank = '', html_options = {})
    field_calsses = 'form-select'
    field_calsses += ' is-invalid' if form.object.errors[attribute].any?

    html_options[:class] = "#{field_calsses} #{html_options[:class]}"

    content_tag(:div, class: 'form-group') do
      concat form.label(attribute, label_text, class: 'form-label fw-bold')
      concat form.send(
        :select,
        attribute,
        collection,
        { include_blank: text_blank },
        html_options
      )
      if form.object.errors[attribute].any?
        concat content_tag(:div, class: 'invalid-feedback') {
          form.object.errors.full_messages_for(attribute).to_sentence
        }
      end
    end
  end

  def render_submit_button(text, icon_name, button_class = 'btn-primary')
    button_tag(type: 'submit', class: "btn #{button_class}") do
      icon_and_text = content_tag(:span, class: 'd-block', data: { loading_target: 'iconText' }) do
        concat render_icon(icon_name)
        concat text
      end

      loading_spinner = content_tag(:span, class: 'd-none', data: { loading_target: 'spinner' }) do
        concat content_tag(:span, '', class: 'spinner-border spinner-border-sm me-2', role: 'status', aria_hidden: true)
        concat I18n.t('actions.sending')
      end

      concat icon_and_text
      concat loading_spinner
    end
  end

  def render_menus(current_params)
    menus = [
      {
        label: I18n.t('menu.dashboards'),
        url: root_path,
        icon: 'bi bi-house-fill',
        controller: 'dashboard'
      }, {
        label: I18n.t('menu.clients'),
        url: clients_path,
        icon: 'bi bi-people-fill',
        controller: 'clients'
      }
    ]

    tag.ul(class: 'navbar-nav me-auto mb-2 mb-lg-0') do
      menus.map do |menu|
        active_class = (current_params[:controller] == menu[:controller]) ? 'active' : ''

        tag.li(class: 'nav-item') do
          link_to(menu[:url], class: "nav-link #{active_class}") do
            concat(tag.i(class: menu[:icon]))
            concat(' ')
            concat(menu[:label])
          end
        end
      end.join.html_safe
    end
  end

  def render_icon(icon_name, no_margin: false)
    tag.i(class: "bi bi-#{icon_name} #{no_margin ? '' : 'me-1'}")
  end
end

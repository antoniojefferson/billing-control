module ClientsHelper
  def render_badge_active(active = false)
    content_tag :span, class: "badge bg-#{active ? 'success' : 'danger'}" do
      I18n.t("activerecord.models.client.messages.active.#{active}")
    end
  end

  def render_billing_status(path_i18n:, status: '')
    cls_badge = ''

    case status
    when 'pending'
      cls_badge = 'warning'
    when 'processing'
      cls_badge = 'info'
    when 'success'
      cls_badge = 'success'
    else
      cls_badge = 'danger'
    end

    content_tag :span, class: "badge bg-#{cls_badge}" do
      I18n.t("#{path_i18n}.#{status}")
    end
  end
end

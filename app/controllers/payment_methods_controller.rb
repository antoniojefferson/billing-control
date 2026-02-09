class PaymentMethodsController < ApplicationController
  def fields
    key = params[:key]
    klass = PaymentMethods::Registry.find(key)
    render json: klass.form_fields
  end
end

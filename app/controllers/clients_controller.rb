class ClientsController < ApplicationController
  before_action :set_client, only: %i[show edit update destroy]

  def index
    @clients = Client.order(:name)
  end

  def new
    @client = Client.new
  end

  def create
    @client = Client.new(client_params)
    if @client.save
      redirect_to @client, notice: I18n.t('activerecord.models.client.messages.created')
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    redirect_to @client if @client.invoiced?
  end

  def update
    if @client.update(client_params)
      redirect_to @client, notice: I18n.t('activerecord.models.client.messages.updated')
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @client.destroy

    redirect_to clients_path, notice: I18n.t('activerecord.models.client.messages.destroy')
  end

  private

  def set_client
    @client = Client.find_by(id: params[:id])
    return unless @client.nil?

    redirect_to clients_path, alert: { error: I18n.t('activerecord.models.client.messages.not_found') }
  end

  def client_params
    params.require(:client).permit(
      :name,
      :due_day,
      :payment_method_key,
      :active,
      payment_method_settings: {}
    )
  end
end

class Admin::OrdersController < ApplicationController
  layout 'admin'
  before_action :set_order, only: [:show, :update_status]

  def index
    @orders = Order.includes(:user)
    @orders = @orders.by_status(params[:status]) if params[:status].present?
    @orders = @orders.where("order_number ILIKE ?", "%#{params[:search]}%") if params[:search].present?

    
    @statuses = Order.distinct.pluck(:status)
  end

  def show
  end

  def update_status
    if @order.update(status: params[:status])
      redirect_to admin_order_path(@order), notice: 'Statut mis à jour avec succès.'
    else
      redirect_to admin_order_path(@order), alert: 'Erreur lors de la mise à jour.'
    end
  end

  private

  def set_order
    @order = Order.find(params[:id])
  end
end

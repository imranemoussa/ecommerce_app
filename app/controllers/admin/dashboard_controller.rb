class Admin::DashboardController < ApplicationController
  layout 'admin'
  def index
    @total_orders = Order.count
    @pending_orders = Order.where(status: 'pending').count
    @total_products = Product.count
    @total_customers = User.where(admin: false).count
    @recent_orders = Order.includes(:user).recent.limit(5)
  end
end

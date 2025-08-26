class OrdersController < ApplicationController
  before_action :set_order, only: [:show, :cancel]

  def index
    # Cette action nécessite une connexion
    unless user_signed_in?
      redirect_to root_path, alert: 'Veuillez vous connecter pour voir vos commandes.'
      return
    end
    @orders = current_user.orders.recent
  end

  def show
  end

  def new
    @order = Order.new
    @cart = @current_cart  # Utiliser @current_cart défini dans ApplicationController
    
    if @cart.empty?
      redirect_to cart_path, alert: 'Votre panier est vide.'
    end
  end

  def create
    @cart = @current_cart

    if @cart.empty?
      redirect_to cart_path, alert: 'Votre panier est vide.'
      return
    end

    @order = Order.new(order_params)
    @order.total = @cart.total_price

    # Associer l'utilisateur s'il est connecté, sinon laisser user_id à nil
    @order.user = current_user if user_signed_in?

    if @order.save
      create_order_items
      @cart.cart_items.destroy_all

      # Nettoyer la session si c'est un panier invité (user_id nil)
      session[:cart_id] = nil if @cart.user_id.nil?

      redirect_to @order, notice: 'Commande passée avec succès! Nous vous contacterons pour la livraison.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def cancel
    if @order.can_be_cancelled?
      @order.update(status: 'cancelled')
      redirect_to @order, notice: 'Commande annulée.'
    else
      redirect_to @order, alert: 'Cette commande ne peut pas être annulée.'
    end
  end

  private

  def set_order
    if user_signed_in?
      @order = current_user.orders.find(params[:id])
    else
      # Pour les clients non connectés, utiliser l'ID direct
      @order = Order.find(params[:id])
      # Ajouter une vérification de sécurité si nécessaire
    end
  end

  def order_params
    params.require(:order).permit(:delivery_address, :phone, :notes, :customer_name, :customer_email)
  end

  def create_order_items
    @cart.cart_items.each do |cart_item|
      @order.order_items.create!(
        product: cart_item.product,
        quantity: cart_item.quantity,
        price: cart_item.product.price
      )
    end
  end
end
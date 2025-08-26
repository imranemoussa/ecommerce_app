class CartsController < ApplicationController
  before_action :set_cart

  def show
  end

  def add_item
    product = Product.find(params[:product_id])
    quantity = params[:quantity].to_i
    quantity = 1 if quantity < 1

    if product.active? && product.stock_quantity >= quantity
      @cart.add_product(product, quantity)
      redirect_to cart_path, notice: 'Produit ajouté au panier avec succès.'
    else
      redirect_back(fallback_location: root_path, alert: 'Produit non disponible ou stock insuffisant.')
    end
  end

  def remove_item
    product = Product.find(params[:product_id])
    @cart.remove_product(product)
    redirect_to cart_path, notice: 'Produit retiré du panier.'
  end

  def update_item
    product = Product.find(params[:product_id])
    quantity = params[:quantity].to_i
    
    if @cart.update_quantity(product, quantity)
      redirect_to cart_path, notice: 'Quantité mise à jour.'
    else
      redirect_to cart_path, alert: 'Erreur lors de la mise à jour.'
    end
  end

  def clear
    @cart.cart_items.destroy_all
    redirect_to cart_path, notice: 'Panier vidé.'
  end

  # Nouvelle action pour forcer la connexion au checkout
  def checkout
    unless user_signed_in?
      session[:checkout_redirect] = true
      redirect_to new_user_session_path, alert: 'Veuillez vous connecter pour finaliser votre commande.'
      return
    end

    # Logique de checkout ici
    redirect_to new_order_path
  end

  private

  def set_cart
    @cart = current_cart
  end
end
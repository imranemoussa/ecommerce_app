class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  #before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :set_current_cart

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:first_name, :last_name, :phone, :address])
    devise_parameter_sanitizer.permit(:account_update, keys: [:first_name, :last_name, :phone, :address])
  end

  def require_admin
    redirect_to root_path unless current_user&.admin?
  end

  def set_current_cart
    @current_cart = current_cart
  end

  # Méthode pour gérer le panier (connecté ou non)
  def current_cart
    if user_signed_in?
      # Utilisateur connecté
      user_cart = current_user.current_cart
      
      # Si l'utilisateur avait un panier en session, on le fusionne
      if session[:cart_id] && session[:cart_id] != user_cart.id
        session_cart = Cart.find_by(id: session[:cart_id])
        if session_cart && !session_cart.empty?
          merge_carts(session_cart, user_cart)
          session_cart.destroy
        end
        session[:cart_id] = nil
      end
      
      user_cart
    else
      # Utilisateur non connecté - utiliser la session
      if session[:cart_id]
        cart = Cart.find_by(id: session[:cart_id])
        return cart if cart
      end
      
      # Créer un nouveau panier anonyme
      cart = Cart.create(user: nil)
      session[:cart_id] = cart.id
      cart
    end
  end

  private

  # Fusionner les paniers (session vers utilisateur)
  def merge_carts(session_cart, user_cart)
    session_cart.cart_items.each do |item|
      existing_item = user_cart.cart_items.find_by(product: item.product)
      if existing_item
        existing_item.quantity += item.quantity
        existing_item.save
      else
        item.update(cart: user_cart)
      end
    end
  end

  def current_guest_cart
    # Vous devez implémenter cette méthode selon votre logique de panier invité
    # Par exemple, en utilisant la session
    @current_guest_cart ||= Cart.find_by(id: session[:cart_id]) || Cart.create
  end
end
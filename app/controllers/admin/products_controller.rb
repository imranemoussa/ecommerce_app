class Admin::ProductsController < ApplicationController
  layout 'admin'
 before_action :set_product, only: [:show, :edit, :update, :destroy, :toggle_active, :toggle_featured]

  def index
    @products = Product.includes(:category)
    
    # Recherche avancée avec pg_search
    if params[:search].present?
      @products = @products.search_by_full_text(params[:search])
    end
    
    @products = @products.where(active: params[:active]) if params[:active].present?
    @products = @products.by_category(params[:category_id]) if params[:category_id].present?

    
    @categories = Category.all
  end

  def show
  end

  def new
    @product = Product.new
    @categories = Category.all
  end

  def create
    @product = Product.new(product_params)
    
    if @product.save
      redirect_to admin_product_path(@product), notice: 'Produit créé avec succès.'
    else
      @categories = Category.all
      render :new
    end
  end

  def edit
    @categories = Category.all
  end

  def update
    if @product.update(product_params)
      redirect_to admin_product_path(@product), notice: 'Produit mis à jour avec succès.'
    else
      @categories = Category.all
      render :edit
    end
  end

  def destroy
    @product.destroy
    redirect_to admin_products_path, notice: 'Produit supprimé avec succès.'
  end

  def toggle_active
    @product.update(active: !@product.active)
    redirect_back(fallback_location: admin_products_path)
  end

  def toggle_featured
    @product.update(featured: !@product.featured)
    redirect_back(fallback_location: admin_products_path)
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :description, :price, :category_id, :active, :featured, 
                                   :stock_quantity, :sku, :meta_title, :meta_description, images: [])
  end
end

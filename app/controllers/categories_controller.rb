class CategoriesController < ApplicationController
  def index
    # SOLUTION: Séparer la logique de recherche et de filtrage
    if params[:search].present?
      # Utiliser search_simple au lieu de search_by_name pour éviter le conflit GROUP BY
      @categories = Category.search_simple(params[:search])
                           .where(id: Product.active.select(:category_id).distinct)
    else
      @categories = Category.with_products
    end
  end

  def show
    @category = Category.find(params[:id])
    @products = @category.products.active.includes(:category, images_attachments: :blob)
    
    # Recherche dans les produits de la catégorie
    if params[:search].present?
      @products = @products.search_by_full_text(params[:search])
    end
    
    # Filtres et tri
    @products = apply_price_filter(@products) if params[:min_price].present? || params[:max_price].present?
    @products = apply_sort(@products)
    
    # Pour les filtres de prix
    @price_ranges = [
      { label: "Moins de 10 000 FCFA", min: 0, max: 10000 },
      { label: "10 000 - 50 000 FCFA", min: 10000, max: 50000 },
      { label: "50 000 - 100 000 FCFA", min: 50000, max: 100000 },
      { label: "Plus de 100 000 FCFA", min: 100000, max: 999999 }
    ]
  rescue ActiveRecord::RecordNotFound
    redirect_to categories_path, alert: 'Catégorie non trouvée.'
  end

  private

  def apply_price_filter(products)
    min_price = params[:min_price].to_f if params[:min_price].present?
    max_price = params[:max_price].to_f if params[:max_price].present?
    
    if min_price && max_price
      products.price_range(min_price, max_price)
    elsif min_price
      products.where('price >= ?', min_price)
    elsif max_price
      products.where('price <= ?', max_price)
    else
      products
    end
  end

  def apply_sort(products)
    case params[:sort]
    when 'price_asc'
      products.sort_by_price_asc
    when 'price_desc'
      products.sort_by_price_desc
    when 'name'
      products.sort_by_name
    when 'newest'
      products.sort_by_newest
    else
      products.order(:id)
    end
  end
end
class ProductsController < ApplicationController
  before_action :set_product, only: [:show]

  def index
    @products = Product.active.includes(:category, images_attachments: :blob)
    
    # Recherche avec pg_search
    if params[:search].present?
      @products = @products.search_by_full_text(params[:search])
    end
    
    # Filtres
    @products = @products.by_category(params[:category_id]) if params[:category_id].present?
    @products = apply_price_filter(@products) if params[:min_price].present? || params[:max_price].present?
    @products = apply_sort(@products)
    
    @categories = Category.all
    @current_category = Category.find(params[:category_id]) if params[:category_id].present?
  end

  def show
    @related_products = Product.active
                              .where(category: @product.category)
                              .where.not(id: @product.id)
                              .includes(:category, images_attachments: :blob)
                              .limit(4)
  end

  def search
    if params[:q].present?
      @results = PgSearch.multisearch(params[:q])
                        .where(searchable_type: ['Product', 'Category'])
                        .includes(:searchable)
                        .limit(10)
      
      @products = @results.select { |r| r.searchable_type == 'Product' && r.searchable.active? }
                         .map(&:searchable)
      
      @categories = @results.select { |r| r.searchable_type == 'Category' }
                           .map(&:searchable)
    else
      @products = []
      @categories = []
    end
    
    render json: {
      products: @products.map do |product|
        {
          id: product.id,
          name: product.name,
          price: product.formatted_price,
          category: product.category.name,
          url: product_path(product),
          image: product.main_image.present? ? url_for(product.main_image.variant(resize_to_limit: [100, 100])) : nil
        }
      end,
      categories: @categories.map do |category|
        {
          id: category.id,
          name: category.name,
          url: category_path(category)
        }
      end
    }
  end

  private

  def set_product
    @product = Product.active.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to products_path, alert: 'Produit non trouvé.'
  end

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
def index
    @query = params[:q]
    
    if @query.present?
      # Recherche globale avec PgSearch
      @results = PgSearch.multisearch(@query)
                        .where(searchable_type: ['Product', 'Category'])
                        .includes(:searchable)
                        .limit(50)
      
      # Séparer les résultats par type
      @products = @results.select { |r| r.searchable_type == 'Product' && r.searchable.active? }
                         .map(&:searchable)
                         .uniq
      
      @categories = @results.select { |r| r.searchable_type == 'Category' }
                           .map(&:searchable)
                           .uniq
      
      # Recherche directe dans les produits avec filtres avancés
      product_search = Product.active.includes(:category, images_attachments: :blob)
                             .search_by_full_text(@query)
      
      # Appliquer les filtres
      product_search = apply_filters(product_search)
      
      # Pagination pour les produits
      @paginated_products = product_search.page(params[:page]).per(12)
      
      # Statistiques
      @total_products = product_search.count
      @total_categories = @categories.count
    else
      @products = []
      @categories = []
      @paginated_products = Product.none.page(params[:page])
      @total_products = 0
      @total_categories = 0
    end
    
    # Pour les filtres
    @all_categories = Category.all
    @price_ranges = [
      { label: "Moins de 10 000 FCFA", min: 0, max: 10000 },
      { label: "10 000 - 50 000 FCFA", min: 10000, max: 50000 },
      { label: "50 000 - 100 000 FCFA", min: 50000, max: 100000 },
      { label: "Plus de 100 000 FCFA", min: 100000, max: 999999 }
    ]
  end

  def suggestions
    query = params[:q]
    
    if query.present? && query.length >= 2
      results = PgSearch.multisearch(query)
                       .where(searchable_type: ['Product', 'Category'])
                       .includes(:searchable)
                       .limit(8)
      
      suggestions = results.map do |result|
        case result.searchable_type
        when 'Product'
          next unless result.searchable.active?
          {
            type: 'product',
            id: result.searchable.id,
            name: result.searchable.name,
            category: result.searchable.category.name,
            price: result.searchable.formatted_price,
            url: product_path(result.searchable)
          }
        when 'Category'
          {
            type: 'category',
            id: result.searchable.id,
            name: result.searchable.name,
            url: category_path(result.searchable)
          }
        end
      end.compact
      
      render json: { suggestions: suggestions }
    else
      render json: { suggestions: [] }
    end
  end

  private

  def apply_filters(products)
    # Filtre par catégorie
    products = products.by_category(params[:category_id]) if params[:category_id].present?
    
    # Filtre par prix
    if params[:min_price].present? || params[:max_price].present?
      min_price = params[:min_price].to_f if params[:min_price].present?
      max_price = params[:max_price].to_f if params[:max_price].present?
      
      if min_price && max_price
        products = products.price_range(min_price, max_price)
      elsif min_price
        products = products.where('price >= ?', min_price)
      elsif max_price
        products = products.where('price <= ?', max_price)
      end
    end
    
    # Tri
    case params[:sort]
    when 'price_asc'
      products = products.sort_by_price_asc
    when 'price_desc'
      products = products.sort_by_price_desc
    when 'name'
      products = products.sort_by_name
    when 'newest'
      products = products.sort_by_newest
    else
      # Tri par pertinence (score de recherche)
      products = products.order('ts_rank(to_tsvector(products.name || \' \' || products.description), plainto_tsquery(?)) DESC', @query)
    end
    
    products
  end
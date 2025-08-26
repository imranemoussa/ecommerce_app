PgSearch.multisearch_options = {
  using: {
    tsearch: {
      prefix: true,
      any_word: true,
      dictionary: "french"
    },
    trigram: {
      threshold: 0.3
    }
  }
}